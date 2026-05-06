# app/models/book_report_log.rb
#
# Mongoid document — stored in MongoDB collection `book_report_logs`.
# Every daily rake task run writes one document here with a snapshot
# of all books at the time of the run.

class BookReportLog
  include Mongoid::Document
  include Mongoid::Timestamps

  # ── Fields ──────────────────────────────────────────────────────
  field :ran_at,       type: DateTime
  field :total_books,  type: Integer
  field :email_sent_to, type: String
  field :status,       type: String,  default: 'success'  # 'success' | 'failed'
  field :error_message, type: String
  field :books_snapshot, type: Array, default: []
  # books_snapshot stores lightweight hashes:
  # [{ id:, title:, author:, isbn:, language: }, ...]

  # ── Indexes ─────────────────────────────────────────────────────
  index({ ran_at: -1 }, background: true)
  index({ status: 1 },  background: true)

  # ── Validations ─────────────────────────────────────────────────
  validates :ran_at,        presence: true
  validates :email_sent_to, presence: true

  # ── Scopes ──────────────────────────────────────────────────────
  scope :successful, -> { where(status: 'success') }
  scope :failed,     -> { where(status: 'failed')  }
  scope :recent,     -> { order(ran_at: :desc)     }
end