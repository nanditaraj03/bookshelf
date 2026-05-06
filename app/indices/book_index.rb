ThinkingSphinx::Index.define :book, with: :active_record, delta: :delayed do
  indexes title,       sortable: true
  indexes author,      sortable: true
  indexes description
end