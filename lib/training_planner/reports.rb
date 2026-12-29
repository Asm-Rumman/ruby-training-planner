# frozen_string_literal: true

module TrainingPlanner
  # Builds plain-text, Markdown and CSV views of the data.
  module Reports
    module_function

    def percent(ratio)
      format('%.0f%%', ratio * 100)
    end

    # One line per session, sorted by date then start time.
    def schedule(store)
      sorted = store.sessions.values.sort_by { |s| [s.date, s.start_minute] }
      return "No sessions yet.\n" if sorted.empty?

      lines = sorted.map do |s|
        "#{s.id}  #{s.date} #{s.start_time}-#{s.end_time}  #{s.title}" \
          "#{s.venue.empty? ? '' : " @ #{s.venue}"}  [#{s.enrolled.size}/#{s.capacity}]"
      end
      lines.join("\n") + "\n"
    end

    def participants(store)
      return "No participants yet.\n" if store.participants.empty?

      store.participants.values.map do |p|
        "#{p.id}  #{p.name}#{p.organization.empty? ? '' : " (#{p.organization})"}"
      end.join("\n") + "\n"
    end

    # Markdown attendance report for every session.
    def attendance_markdown(store)
      out = ["# Attendance report\n"]
      out << "| Session | Date | Enrolled | Attended | Rate |"
      out << "|---|---|---|---|---|"
      store.sessions.values.sort_by { |s| [s.date, s.start_minute] }.each do |s|
        out << "| #{s.id} #{s.title} | #{s.date} | #{s.enrolled.size}/#{s.capacity} | " \
               "#{s.attended.size} | #{percent(s.attendance_rate)} |"
      end
      out << ''
      out << "Overall attendance: #{percent(overall_rate(store))}"
      out.join("\n") + "\n"
    end

    def overall_rate(store)
      enrolled = store.sessions.values.sum { |s| s.enrolled.size }
      return 0.0 if enrolled.zero?

      store.sessions.values.sum { |s| s.attended.size }.to_f / enrolled
    end

    # CSV roster: one row per enrolled person per session.
    def roster_csv(store)
      rows = ['session_id,session_title,date,participant_id,participant_name,organization,attended']
      store.sessions.values.sort_by { |s| [s.date, s.start_minute] }.each do |s|
        s.enrolled.each do |pid|
          p = store.participant(pid)
          rows << [s.id, s.title, s.date, p.id, p.name, p.organization,
                   s.attended.include?(pid) ? 'yes' : 'no'].map { |v| csv_cell(v) }.join(',')
        end
      end
      rows.join("\n") + "\n"
    end

    # Quote a CSV cell when it contains a comma, quote or newline.
    def csv_cell(value)
      text = value.to_s
      return text unless text.match?(/[",\n]/)

      "\"#{text.gsub('"', '""')}\""
    end
  end
end
