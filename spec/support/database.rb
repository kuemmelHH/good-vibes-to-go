require "pg"

# Fresh Postgres database with supabase-setup.sql loaded, as Supabase has it:
# roles anon and authenticated exist, the browser calls functions as anon.
# Connection: DATABASE_URL (CI) or the local default socket.
module TestDatabase
  SETUP_SQL = File.expand_path("../../supabase-setup.sql", __dir__)
  DB_NAME = "good_vibes_spec"

  module_function

  def admin_url
    ENV.fetch("DATABASE_URL", "postgres:///postgres")
  end

  def setup!
    admin = PG.connect(admin_url)
    admin.exec("DROP DATABASE IF EXISTS #{DB_NAME}")
    admin.exec("CREATE DATABASE #{DB_NAME}")
    %w[anon authenticated].each do |role|
      admin.exec("DO $$ BEGIN CREATE ROLE #{role} NOLOGIN; EXCEPTION WHEN duplicate_object THEN NULL; END $$")
    end
    admin.close
    connection.exec(File.read(SETUP_SQL))
  end

  def connection
    @connection ||= PG.connect(admin_url.sub(%r{/[^/?]*(\?|$)}, "/#{DB_NAME}\\1"))
  end

  def in_rollback
    connection.exec("BEGIN")
    yield
  ensure
    connection.exec("RESET ROLE")
    connection.exec("ROLLBACK")
  end
end
