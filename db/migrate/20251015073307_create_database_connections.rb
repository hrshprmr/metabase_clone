class CreateDatabaseConnections < ActiveRecord::Migration[8.0]
  def change
    create_table :database_connections do |t|
      t.string :name
      t.string :adapter
      t.string :host
      t.integer :port
      t.string :database
      t.string :username
      t.string :password

      t.timestamps
    end
  end
end
