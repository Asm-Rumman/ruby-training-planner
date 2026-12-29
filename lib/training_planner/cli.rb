# frozen_string_literal: true

require 'optparse'

module TrainingPlanner
  # Command-line front end. Returns a process exit status (0 ok, 1 user error, 2 usage).
  class CLI
    DEFAULT_DATA = 'trainplan.json'

    HELP = <<~TEXT
      Usage: trainplan [--data FILE] <command> [args]

      Commands:
        add-participant NAME [ORGANIZATION]
        add-session TITLE DATE START END [--venue V] [--capacity N]
        enroll PARTICIPANT_ID SESSION_ID
        attend PARTICIPANT_ID SESSION_ID
        schedule                 list sessions by date and time
        participants             list participants
        conflicts                show venue double-bookings
        report [--csv]           attendance report (Markdown, or CSV roster)
        version

      Data file: --data FILE, or the TRAINPLAN_DATA environment variable, or ./#{DEFAULT_DATA}
    TEXT

    def initialize(argv, out: $stdout, err: $stderr, env: ENV)
      @argv = argv.dup
      @out = out
      @err = err
      @env = env
    end

    def run
      data_path = extract_data_option
      command = @argv.shift
      return usage if command.nil? || %w[-h --help help].include?(command)
      return say("trainplan #{VERSION}") if command == 'version'

      store = Store.new(data_path || @env['TRAINPLAN_DATA'] || DEFAULT_DATA)
      dispatch(command, store)
    rescue Error => e
      @err.puts "Error: #{e.message}"
      1
    end

    private

    def dispatch(command, store)
      case command
      when 'add-participant' then add_participant(store)
      when 'add-session' then add_session(store)
      when 'enroll' then enroll(store)
      when 'attend' then attend(store)
      when 'schedule' then say(Reports.schedule(store))
      when 'participants' then say(Reports.participants(store))
      when 'conflicts' then conflicts(store)
      when 'report' then report(store)
      else
        @err.puts "Unknown command '#{command}'. Run 'trainplan help'."
        2
      end
    end

    def add_participant(store)
      name, org = @argv
      person = store.add_participant(name: name, organization: org)
      store.save
      say("Added #{person.id}: #{person.name}")
    end

    def add_session(store)
      options = { venue: '', capacity: 20 }
      OptionParser.new do |o|
        o.on('--venue V') { |v| options[:venue] = v }
        o.on('--capacity N') { |n| options[:capacity] = n }
      end.parse!(@argv)
      title, date, start_time, end_time = @argv
      session = store.add_session(title: title, date: date, start_time: start_time,
                                  end_time: end_time, **options)
      store.save
      say("Added #{session.id}: #{session.title} on #{session.date} #{session.start_time}-#{session.end_time}")
    rescue OptionParser::ParseError => e
      raise Error, e.message
    end

    def enroll(store)
      pid, sid = @argv
      store.enroll(pid, sid)
      store.save
      say("Enrolled #{pid} in #{sid} (#{store.session(sid).seats_left} seats left)")
    end

    def attend(store)
      pid, sid = @argv
      store.mark_attended(pid, sid)
      store.save
      say("Marked #{pid} as attended in #{sid}")
    end

    def conflicts(store)
      pairs = Scheduler.venue_conflicts(store.sessions.values)
      return say('No venue conflicts.') if pairs.empty?

      pairs.each do |a, b|
        @out.puts "CONFLICT at #{a.venue}: #{a.id} (#{a.start_time}-#{a.end_time}) overlaps " \
                  "#{b.id} (#{b.start_time}-#{b.end_time}) on #{a.date}"
      end
      0
    end

    def report(store)
      if @argv.include?('--csv')
        @out.print Reports.roster_csv(store)
      else
        @out.print Reports.attendance_markdown(store)
      end
      0
    end

    def extract_data_option
      index = @argv.index('--data')
      return nil unless index

      value = @argv[index + 1]
      raise Error, '--data needs a file path' if value.nil?

      @argv.slice!(index, 2)
      value
    end

    def say(text)
      @out.puts(text)
      0
    end

    def usage
      @out.puts HELP
      0
    end
  end
end
