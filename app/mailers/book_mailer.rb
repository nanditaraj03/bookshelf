class BookMailer < ApplicationMailer
  default from: 'noreply@bookshelf.example.com'

  def daily_report(recipient, books)
    @books  = books
    @total  = books.size
    @ran_at = Time.current
    mail(
      to:      recipient,
      subject: "Daily Book Report — #{@ran_at.strftime('%d %b %Y')} (#{@total} books)"
    )
  end
end