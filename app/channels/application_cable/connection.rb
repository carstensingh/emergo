module ApplicationCable
  class Connection < ActionCable::Connection::Base

    identified_by :current_user

    #running when browser opens websocket
    def connect
      curr_user_id = request.session[:user_id]

      if curr_user_id == nil

        #user is able to watch the game, in the case they are not logged in
        self.current_user = nil

      else

        found = User.find_by(id: curr_user_id)
        self.current_user = found
        
      end
    end
  end
end