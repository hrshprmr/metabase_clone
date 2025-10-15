require "test_helper"

class DatabaseConnectionsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get database_connections_index_url
    assert_response :success
  end

  test "should get show" do
    get database_connections_show_url
    assert_response :success
  end
end
