# frozen_string_literal: true

# Updated class diagram (view).
# All terminal input and output. Answers are returned stripped and in lower
# case, so "C5" and "c5" mean the same square. "q" means quit.

class Console

  BAD_INPUT = "Bad input (wrong format, off the board, or not a playable square)"

  # say(text : String) : void
  def say(text)
    $stdout.puts text
  end

  # ask(prompt :String) : String
  def ask(prompt)
    $stdout.print prompt
    $stdout.flush
    line = $stdin.gets
    # Input closed (Ctrl-D / end of piped input): fail loudly instead of
    # letting a retry loop spin forever.
    raise EOFError, "Input closed" if line.nil?

    line.strip
  end

  # askSquare(prompt : String, allowed : List <String>) : String
  # Keeps asking until the answer is one of allowed, or "q".
  def askSquare(prompt, allowed)
    names = allowed.map { |name| name.to_s.downcase }
    loop do
      answer = ask(prompt).downcase
      return answer if isQuit(answer) || names.include?(answer)

      say BAD_INPUT
    end
  end

  private

  # True if the Player's answer is a request to quit ("q").
  def isQuit(answer)
    answer.to_s.strip.downcase == "q"
  end
end
