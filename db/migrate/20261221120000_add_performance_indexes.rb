class AddPerformanceIndexes < ActiveRecord::Migration[6.0]
  def change
    add_index :posts, :user_id unless index_exists?(:posts, :user_id)
    add_index :posts, :updated_at unless index_exists?(:posts, :updated_at)
    add_index :comments, :post_id unless index_exists?(:comments, :post_id)
    add_index :comments, :user_id unless index_exists?(:comments, :user_id)
  end
end
