require "test_helper"

module ApplicationCable
  class ConnectionTest < ActionCable::Connection::TestCase
    test "rejects visitors who are not signed in" do
      assert_reject_connection { connect }
    end

    test "connects with the login session" do
      branch = Branch.new(company: Company.create!(title: "회사"), title: "지점").tap { |b| b.save!(validate: false) }
      user = User.create!(email: "member@example.com", branch: branch, name: "회원", password: "a12345")
      cookies.signed[:session_id] = user.sessions.create!.id

      connect
      assert_equal user, connection.current_user
    end
  end
end
