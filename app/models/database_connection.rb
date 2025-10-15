class DatabaseConnection < ApplicationRecord
  def fetch_tables
    begin
      # Try establishing a dynamic connection
      ActiveRecord::Base.establish_connection(
        adapter: adapter,
        host: host,
        port: port,
        database: database,
        username: username,
        password: password
      )

      # Fetch and return table list
      tables = ActiveRecord::Base.connection.tables
      { success: true, tables: tables }
    rescue PG::ConnectionBad, Mysql2::Error, ActiveRecord::ConnectionNotEstablished => e
      Rails.logger.error("Database connection failed: #{e.message}")
      { success: false, error: "Unable to connect to database. Please check your username/password or host." }
    rescue => e
      Rails.logger.error("Unexpected error fetching tables: #{e.message}")
      { success: false, error: "Unexpected error: #{e.message}" }
    ensure
      ActiveRecord::Base.connection_pool.disconnect!
    end
  end
end
