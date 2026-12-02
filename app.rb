require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/' do        
        redirect('/todos')
    end

    get '/todos' do
        @todos = db.execute("SELECT * FROM todos")
        erb(:'todos/index')
    end

    get '/todos/new' do
      erb :'todos/new'
    end

    post '/todos' do
      name = params['todo_name']
      description = params['todo_description']

      db.execute(
        'INSERT INTO todos (name, description, completed) VALUES (?, ?, 0)',
        [name, description]
      ) 

      redirect '/todos'
    end

    get '/todos/:id/edit' do |id|
        @todo = db.execute('SELECT * FROM todos WHERE id = ?', [id]).first
        erb :'todos/edit'
    end

    post '/todos/:id/update' do |id|
      name = params['todo_name']
      description = params['todo_description']

    db.execute(
      'UPDATE todos SET name = ?, description = ? WHERE id = ?',
      [name, description, id]
    )

    redirect '/todos'
    end

    post '/todos/:id/delete' do |id|
      db.execute('DELETE FROM todos WHERE id = ?', [id])
      redirect '/todos'
    end 
end