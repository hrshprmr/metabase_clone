Rails.application.routes.draw do
  resources :database_connections, only: [:index, :show, :new, :create] do
    member do
      get 'table_data/:table_name', to: 'database_connections#table_data', as: 'table_data'
      get 'table_data/:table_name/edit/:row_id', to: 'database_connections#edit_row', as: 'edit_table_row'
      patch 'table_data/:table_name/update/:row_id', to: 'database_connections#update_row', as: 'update_table_row'
      delete 'table_data/:table_name/delete/:row_id', to: 'database_connections#delete_row', as: 'delete_table_row'
    end
  end
end