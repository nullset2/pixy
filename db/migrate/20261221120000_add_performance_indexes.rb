class AddPerformanceIndexes < ActiveRecord::Migration[6.0]
  def change
    add_index :posts, :user_id, if_not_exists: true
    add_index :posts, :updated_at, if_not_exists: true
    add_index :comments, :post_id, if_not_exists: true
    add_index :comments, :user_id, if_not_exists: true
  end
end
