namespace :book_report do
  desc "Send daily book list email and log the run to MongoDB"
  task :send_daily, [:recipient] => :environment do |_task, args|
    recipient = args[:recipient].presence ||
                ENV.fetch('REPORT_EMAIL') { 'admin@bookshelf.example.com' }

    ran_at = Time.current

    books_snapshot = Book.order(:title).map do |book|
      {
        id:       book.id,
        title:    book.title,
        author:   book.author,
        isbn:     book.isbn,
        language: book.language
      }
    end

    BookMailer.daily_report(recipient, books_snapshot).deliver_now

    BookReportLog.create!(
      ran_at:         ran_at,
      total_books:    books_snapshot.size,
      email_sent_to:  recipient,
      status:         'success',
      books_snapshot: books_snapshot
    )

    puts "[BookReport] Done. #{books_snapshot.size} books reported."

  rescue => e
    BookReportLog.create!(
      ran_at:        ran_at || Time.current,
      total_books:   0,
      email_sent_to: recipient || 'unknown',
      status:        'failed',
      error_message: "#{e.class}: #{e.message}"
    )
    raise
  end
end