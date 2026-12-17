require "test_helper"

# Capybara 3.40 uses a command that new versions of Chrome refuse, to clear the storage after each test.
# This clears the cookies instead. It can be deleted once Capybara is updated.
module ClearCookies
  private

  def execute_cdp(command, params = {})
    if command == "Storage.clearDataForOrigin"
      super("Network.clearBrowserCookies")
    else
      super
    end
  end
end

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include Devise::Test::IntegrationHelpers

  driven_by :selenium, using: :headless_chrome, screen_size: [1500, 1000]
  Capybara::Selenium::Driver::ChromeDriver.prepend(ClearCookies)
end
