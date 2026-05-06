class BooksController < ApplicationController
  def index
    @books = Book.order(created_at: :desc).page(params[:page]).per(12)
  end

  def show
    @book = Book.find(params[:id])
  end

  def new
    @book = Book.new
  end

  def create
    @book = Book.new(book_params)
    if @book.save
      redirect_to @book, notice: 'Book created successfully!'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @book = Book.find(params[:id])
  end

  def update
    @book = Book.find(params[:id])
    if @book.update(book_params)
      redirect_to @book, notice: 'Book updated successfully!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @book = Book.find(params[:id])
    @book.destroy
    redirect_to books_path, notice: 'Book deleted successfully!'
  end

  def search
    @keyword = params[:q].to_s.strip
    @books = if @keyword.present?
      Book.where("title LIKE ? OR author LIKE ? OR description LIKE ?",
        "%#{@keyword}%", "%#{@keyword}%", "%#{@keyword}%")
    else
      Book.none
    end
  end

  private

  def book_params
    params.require(:book).permit(:title, :author, :isbn, :description, :language, :cover_image)
  end
end