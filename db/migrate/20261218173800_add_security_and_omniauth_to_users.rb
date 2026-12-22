# frozen_string_literal: true

class AddSecurityAndOmniauthToUsers < ActiveRecord::Migration[8.1]
  def up
    change_table :users do |t|
      ## Confirmable
      t.string   :confirmation_token
      t.datetime :confirmed_at
      t.datetime :confirmation_sent_at
      t.string   :unconfirmed_email

      ## Lockable
      t.integer  :failed_attempts, default: 0, null: false
      t.string   :unlock_token
      t.datetime :locked_at

      ## Trackable
      t.integer  :sign_in_count, default: 0, null: false
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string   :current_sign_in_ip
      t.string   :last_sign_in_ip

      ## OmniAuth
      t.string   :provider
      t.string   :uid
    end

    add_index :users, :confirmation_token, unique: true
    add_index :users, :unlock_token,       unique: true
    add_index :users, [:provider, :uid],   unique: true

    # Backfill existing users as confirmed so seeded/test accounts are not locked out
    execute "UPDATE users SET confirmed_at = NOW() WHERE confirmed_at IS NULL"

    # Remove legacy has_secure_password column if present
    remove_column :users, :password_digest, :string if column_exists?(:users, :password_digest)
  end

  def down
    add_column :users, :password_digest, :string unless column_exists?(:users, :password_digest)

    remove_index :users, [:provider, :uid]
    remove_index :users, :unlock_token
    remove_index :users, :confirmation_token

    remove_columns :users,
                   :confirmation_token, :confirmed_at, :confirmation_sent_at, :unconfirmed_email,
                   :failed_attempts, :unlock_token, :locked_at,
                   :sign_in_count, :current_sign_in_at, :last_sign_in_at, :current_sign_in_ip, :last_sign_in_ip,
                   :provider, :uid
  end
end
