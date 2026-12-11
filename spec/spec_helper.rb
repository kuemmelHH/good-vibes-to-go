require_relative "support/database"
require_relative "support/mailbox_steps"

RSpec.configure do |config|
  config.include MailboxSteps
  config.before(:suite) { TestDatabase.setup! }
  config.around(:each) { |example| TestDatabase.in_rollback { example.run } }
  config.disable_monkey_patching!
  config.order = :random
end
