class DatabaseConnection < ApplicationRecord
  ADAPTERS = %w[postgresql mysql2].freeze

  before_validation :normalize_attributes

  validates :name, presence: true, uniqueness: true, length: { maximum: 100 }
  validates :adapter, presence: true, inclusion: { in: ADAPTERS }
  validates :host, presence: true, length: { maximum: 255 }
  validates :database, presence: true
  validates :username, presence: true
  validates :port, numericality: { only_integer: true, greater_than: 0, less_than: 65_536 }, allow_nil: true

  def fetch_tables
    begin
      ActiveRecord::Base.establish_connection(
        adapter: adapter,
        host: host,
        port: port,
        database: database,
        username: username,
        password: password
      )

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

  private

  def normalize_attributes
    self.name = name.to_s.strip
    self.adapter = adapter.to_s.strip
    self.host = host.to_s.strip
    self.database = database.to_s.strip
    self.username = username.to_s.strip
  end

  def check_connectivity
    return if errors.any? # skip if basic validations failed
    result = fetch_tables
    errors.add(:base, result[:error] || "Unable to connect to database") unless result[:success]
  end
end