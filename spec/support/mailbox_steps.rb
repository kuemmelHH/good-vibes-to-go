require "json"

# Steps by intent, called exactly as the page calls them: as the anon role.
module MailboxSteps
  Person = Struct.new(:id, :pkey)
  Room = Struct.new(:code, :admin_key)

  def as_browser(sql, params = [])
    db = TestDatabase.connection
    db.exec("SAVEPOINT browser_call")
    db.exec("SET LOCAL ROLE anon")
    result = db.exec_params(sql, params).to_a
    db.exec("RESET ROLE")
    db.exec("RELEASE SAVEPOINT browser_call")
    result
  rescue PG::Error
    db.exec("ROLLBACK TO SAVEPOINT browser_call")
    db.exec("RESET ROLE")
    raise
  end

  def create_mailbox(code)
    row = as_browser("select * from gv_create_room($1)", [code]).first
    Room.new(row["code"], row["admin_key"])
  end

  def join(room, name)
    row = as_browser("select * from gv_join($1, $2)", [room.code, name]).first
    Person.new(row["id"], row["pkey"])
  end

  def write_letter(room, from:, to:, text:, key: from.pkey)
    as_browser("select gv_send($1, $2, $3, $4, $5, '', 'heart')", [room.code, from.id, key, to.id, text])
  end

  def close_and_open_letters(room)
    as_browser("select gv_admin_set($1, $2, true, true)", [room.code, room.admin_key])
  end

  def letters_of(room, person, key: person.pkey)
    as_browser("select * from gv_inbox($1, $2, $3)", [room.code, person.id, key]).map { |r| r["a1"] }
  end

  def letters_with_sender(room, person, key: person.pkey)
    as_browser("select a1, from_name from gv_inbox($1, $2, $3)", [room.code, person.id, key]).map { |r| [r["a1"], r["from_name"]] }
  end

  def remove_person(room, person)
    as_browser("select gv_admin_remove($1, $2, $3)", [room.code, room.admin_key, person.id])
  end

  def my_letters(room, person, key: person.pkey)
    as_browser("select * from gv_my_letters($1, $2, $3)", [room.code, person.id, key])
  end

  def change_letter(room, person, letter_id, text:, key: person.pkey)
    as_browser("select gv_letter_update($1, $2, $3, $4, $5, '', 'star')", [room.code, person.id, key, letter_id, text])
  end

  def delete_letter(room, person, letter_id, key: person.pkey)
    as_browser("select gv_letter_delete($1, $2, $3, $4)", [room.code, person.id, key, letter_id])
  end

  def close_mailbox(room)
    as_browser("select gv_admin_set($1, $2, false, true)", [room.code, room.admin_key])
  end

  def mailbox_state(room, person)
    JSON.parse(as_browser("select gv_state($1, $2, $3) as s", [room.code, person.id, person.pkey]).first["s"])
  end
end
