class DatabaseConnectionsController < ApplicationController

  before_action :set_database_connection,  only: [:show, :table_data, :edit_row, :update_row, :delete_row]
  before_action :validate_table_param,     only: [:table_data, :edit_row, :update_row, :delete_row]
  before_action :validate_row_id_param,    only: [:edit_row, :update_row, :delete_row]
  before_action :normalize_pagination,     only: [:table_data]
  def index
    @database_connections = DatabaseConnection.all
  end

  def show
    @database_connection = DatabaseConnection.find(params[:id])
  
    result = @database_connection.fetch_tables
  
    if result[:success]
      @tables = result[:tables]
    else
      Rails.logger.warn(result[:error])
      redirect_to database_connections_path, alert: result[:error] and return
    end
  end
  
  def new
    @database_connection = DatabaseConnection.new
  end

  def create
    @database_connection = DatabaseConnection.new(database_connection_params)
    if @database_connection.save
      redirect_to database_connections_path, notice: 'Database connection was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def table_data
    @database_connection = DatabaseConnection.find(params[:id])
    table_name = params[:table_name]

    begin
      # Establish a connection to the database
      ActiveRecord::Base.establish_connection(
        adapter: @database_connection.adapter,
        host: @database_connection.host,
        port: @database_connection.port,
        database: @database_connection.database,
        username: @database_connection.username,
        password: @database_connection.password
      )

      # Fetch data from the specified table
      @table_data = ActiveRecord::Base.connection.exec_query("SELECT * FROM #{table_name}")
    rescue => e
      Rails.logger.error("Error fetching table data: #{e.message}")
      @table_data = []
    ensure
      ActiveRecord::Base.connection_pool.disconnect!
    end
  end

  def edit_row
    @database_connection = DatabaseConnection.find(params[:id])
    table_name = params[:table_name]
    row_id = params[:row_id]
  
    begin
      # Establish a connection to the database
      ActiveRecord::Base.establish_connection(
        adapter: @database_connection.adapter,
        host: @database_connection.host,
        port: @database_connection.port,
        database: @database_connection.database,
        username: @database_connection.username,
        password: @database_connection.password
      )
  
      # Fetch the row data by ID
      @row_data = ActiveRecord::Base.connection.exec_query("SELECT * FROM #{table_name} WHERE id = #{row_id}").first
      @columns = @row_data.keys
    rescue => e
      Rails.logger.error("Error fetching row data: #{e.message}")
      redirect_to table_data_database_connection_path(@database_connection, table_name: table_name), alert: "Unable to fetch row data."
    ensure
      ActiveRecord::Base.connection_pool.disconnect!
    end
  end

  def update_row
    @database_connection = DatabaseConnection.find(params[:id])
    table_name = params[:table_name]
    row_id = params[:row_id]
  
    begin
      # Establish a connection to the database
      ActiveRecord::Base.establish_connection(
        adapter: @database_connection.adapter,
        host: @database_connection.host,
        port: @database_connection.port,
        database: @database_connection.database,
        username: @database_connection.username,
        password: @database_connection.password
      )
  
      # Permit and fetch the row_data parameters
      row_data = params.require(:row_data).permit!.to_h
  
      # Build the SQL update query
      update_query = "UPDATE #{table_name} SET "
      update_query += row_data.map { |column, value| "#{column} = '#{value}'" }.join(", ")
      update_query += " WHERE id = #{row_id}"
  
      # Execute the update query
      ActiveRecord::Base.connection.execute(update_query)
      redirect_to table_data_database_connection_path(@database_connection, table_name: table_name), notice: "Row updated successfully."
    rescue => e
      Rails.logger.error("Error updating row: #{e.message}")
      redirect_to edit_table_row_database_connection_path(@database_connection, table_name: table_name, row_id: row_id), alert: "Unable to update row."
    ensure
      ActiveRecord::Base.connection_pool.disconnect!
    end
  end

  def delete_row
    @database_connection = DatabaseConnection.find(params[:id])
    table_name = params[:table_name]
    row_id = params[:row_id]

    begin
      # Establish a connection to the database
      ActiveRecord::Base.establish_connection(
        adapter: @database_connection.adapter,
        host: @database_connection.host,
        port: @database_connection.port,
        database: @database_connection.database,
        username: @database_connection.username,
        password: @database_connection.password
      )

      # Execute the delete query
      ActiveRecord::Base.connection.execute("DELETE FROM #{table_name} WHERE id = #{row_id}")
      redirect_to database_connections_path, notice: "Row deleted successfully."
    rescue => e
      Rails.logger.error("Error deleting row: #{e.message}")
      redirect_to table_data_database_connection_path(@database_connection, table_name: table_name), alert: "Unable to delete row."
    ensure
      ActiveRecord::Base.connection_pool.disconnect!
    end
  end

  private

  def set_database_connection
    @database_connection = DatabaseConnection.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to database_connections_path, alert: "Connection not found." and return
  end
  
  def validate_table_param
    table = params[:table_name].to_s
    if table.blank?
      redirect_back fallback_location: database_connections_path, alert: "Table name is required." and return
    end
  
    result = @database_connection.fetch_tables
    unless result[:success]
      redirect_to database_connections_path, alert: result[:error] and return
    end
  
    unless result[:tables].include?(table)
      redirect_to database_connection_path(@database_connection), alert: "Unknown table: #{table}." and return
    end
  end
  
  def validate_row_id_param
    rid = params[:row_id].to_s
    unless rid.present? && rid.match?(/\A\d+\z/)
      redirect_back fallback_location: database_connection_path(@database_connection), alert: "Invalid row id." and return
    end
  end
  
  def normalize_pagination
    params[:page] = params[:page].to_i
    params[:page] = 1 if params[:page] < 1
  end

  def database_connection_params
    params.require(:database_connection).permit(:name, :adapter, :host, :port, :database, :username, :password)
  end
end