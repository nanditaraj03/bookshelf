module Api
  module V1
    class BooksController < ApplicationController

      before_action :set_book, only: %i[show update destroy]
      skip_before_action :verify_authenticity_token
      
      REDIS_SEARCH_TTL = 1.week.to_i
      SEARCH_PER_PAGE  = 10

      def index
        books = Book.order(created_at: :desc)
        books = books.page(params[:page]).per(per_page)
        render json: {
          books: books.map { |b| book_json(b) },
          meta:  pagination_meta(books)
        }
      end

      def search
        Rails.logger.info "=== SEARCH START ==="

        keyword = params[:q].to_s.strip
        Rails.logger.info "keyword: #{keyword.inspect}"

        if keyword.blank?
          return render json: { error: 'Please provide a search keyword via ?q=...' },
                        status: :bad_request
        end

        redis_key   = search_cache_key(keyword)
        cached_page = params[:page].to_i
        cached_page = 1 if cached_page < 1

        Rails.logger.info "redis_key: #{redis_key}"
        Rails.logger.info "cached_page: #{cached_page}"

        # ── 1. REDIS CACHE ──────────────────────────────────────────
        cached = $redis.with { |r| r.hget(redis_key, cached_page.to_s) }
        Rails.logger.info "cache_hit: #{cached.present?}"

        if cached
          Rails.logger.info "returning cached response"
          return render json: JSON.parse(cached).merge(
            source: 'cache',
            cache_key: redis_key
          )
        end

        results = nil
        source  = nil

        # ── 2. SPHINX SEARCH ────────────────────────────────────────
        begin
          Rails.logger.info "Trying Sphinx search..."

          results = ThinkingSphinx.search(
            keyword,
            page:     cached_page,
            per_page: search_per_page
          )

          if results.present?
            source = 'sphinx'
            Rails.logger.info "Sphinx success: #{results.size} results"
          else
            Rails.logger.warn "Sphinx returned empty"
          end

        rescue ThinkingSphinx::ConnectionError,
               ThinkingSphinx::SphinxError,
               StandardError => e
          Rails.logger.error "Sphinx failed: #{e.message}"
          results = nil
        end

        # ── 3. DB FALLBACK ──────────────────────────────────────────
        if results.blank?
          Rails.logger.info "Falling back to DB search..."

          query = "%#{keyword}%"
          results = Book.where(
            "title LIKE ? OR author LIKE ? OR description LIKE ?",
            query, query, query
          ).page(cached_page).per(search_per_page)

          source = 'db'
          Rails.logger.info "DB results_count: #{results.size}"
        end

        # ── 4. MAP RESULTS ──────────────────────────────────────────
        books = results.map do |b|
          begin
            book_json(b)
          rescue => e
            Rails.logger.error "book_json failed for book_id=#{b.id}: #{e.message}"
            nil
          end
        end.compact

        Rails.logger.info "mapped_books_count: #{books.size}"

        meta = pagination_meta(results)
        Rails.logger.info "meta: #{meta.inspect}"

        payload = {
          query:  keyword,
          source: source,
          books:  books,
          meta:   meta
        }

        # ── 5. CACHE STORE ──────────────────────────────────────────
        $redis.with do |r|
          r.hset(redis_key, cached_page.to_s, payload.to_json)
          r.expire(redis_key, REDIS_SEARCH_TTL)
        end

        Rails.logger.info "cache_saved"
        Rails.logger.info "=== SEARCH END ==="

        render json: payload
      end

      def show
        render json: { book: book_json(@book, detailed: true) }
      end

      def create
        book = Book.new(book_params)
        book.save!
        render json: { book: book_json(book, detailed: true), message: 'Book created successfully' },
               status: :created
      end

      def update
        @book.update!(book_params)
        invalidate_search_cache!
        render json: { book: book_json(@book, detailed: true), message: 'Book updated successfully' }
      end

      def destroy
        @book.destroy!
        invalidate_search_cache!
        render json: { message: 'Book deleted successfully' }, status: :ok
      end

      private

      def set_book
        @book = Book.find(params[:id])
      end

      def book_params
        params.require(:book).permit(
          :title, :author, :isbn, :description, :language, :cover_image
        )
      end

      def book_json(book, detailed: false)
        base = {
          id:         book.id,
          title:      book.title,
          author:     book.author,
          isbn:       book.isbn,
          language:   book.language,
          created_at: book.created_at,
          updated_at: book.updated_at
        }
        if detailed
          base.merge!(
            description: book.description,
            cover_image: book.cover_image.attached? ? url_for(book.cover_image) : nil
          )
        end
        base
      end

      def search_cache_key(keyword)
        normalised = keyword.downcase.gsub(/[^a-z0-9\s]/, '').gsub(/\s+/, '_')
        "bookshelf:search:#{normalised}"
      end

      def invalidate_search_cache!
        $redis.with do |r|
          cursor = '0'
          loop do
            cursor, keys = r.scan(cursor, match: 'bookshelf:search:*', count: 100)
            r.del(*keys) if keys.any?
            break if cursor == '0'
          end
        end
      rescue => e
        Rails.logger.warn "[Redis] Cache invalidation failed: #{e.message}"
      end

      def per_page
        [[params.fetch(:per_page, 25).to_i, 1].max, 100].min
      end

      def search_per_page
        [[params.fetch(:per_page, SEARCH_PER_PAGE).to_i, 1].max, 50].min
      end

    end
  end
end