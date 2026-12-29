# ruby-training-planner

A small command-line tool, written in plain Ruby with no gems, for planning training sessions:
schedule sessions, enrol participants, stop double-booked people, spot rooms booked twice and
produce attendance reports. Data lives in one human-readable JSON file.

This is a learning and portfolio project written with Claude. It uses made-up sample data only.

## Problem it solves

Small teams that run workshops often track sessions in loose spreadsheets. Clashes (one person in two
overlapping workshops, one room used twice) and attendance totals are easy to miss. This tool checks
those rules automatically and prints a clean report.

## Features

* Add participants and sessions with validated dates (`YYYY-MM-DD`) and 24-hour times
* Capacity limits and automatic seat counting
* Enrolment is refused when the person already has an overlapping session
* Venue conflict finder (same room, overlapping time, case-insensitive)
* Attendance marking, per-session and overall attendance rates
* Markdown attendance report and CSV roster export (cells with commas or quotes are escaped correctly)
* Friendly error messages and clear exit codes

## Tech stack

* Ruby 3.x (standard library only: `json`, `date`, `optparse`, `fileutils`)
* Minitest for tests, Rake as the test runner

## Project structure

~~~text
ruby-training-planner/
  bin/trainplan                      executable entry point
  lib/training_planner.rb            loads everything, defines VERSION and Error
  lib/training_planner/participant.rb
  lib/training_planner/session.rb    validation, capacity, attendance
  lib/training_planner/store.rb      JSON persistence, id generation, enrolment rules
  lib/training_planner/scheduler.rb  overlap and venue-conflict logic
  lib/training_planner/reports.rb    schedule, Markdown and CSV output
  lib/training_planner/cli.rb        command parsing and exit codes
  test/                              Minitest suites for each module plus the CLI
  data/sample.json                   made-up demo data
  docs/USAGE.md                      full command reference
  Rakefile
~~~

## Setup

~~~bash
git clone https://github.com/Asm-Rumman/ruby-training-planner.git
cd ruby-training-planner
ruby -v          # 3.0 or newer
~~~

No `bundle install` is needed.

## Usage

~~~bash
cp data/sample.json my-plan.json
export TRAINPLAN_DATA=my-plan.json

bin/trainplan schedule
bin/trainplan conflicts
bin/trainplan report
bin/trainplan add-participant "Rima Akter" "Field Team"
bin/trainplan enroll P4 S3
~~~

Example output (with the sample data): `schedule` prints three lines such as
`S1  2027-02-02 09:00-12:00  Basic first aid @ Training Room 1  [3/3]`. `conflicts` reports that S1 and S2
overlap in Training Room 1 on 2027-02-02. `report` prints a Markdown table with one row per session and
a line `Overall attendance: 33%`. See [docs/USAGE.md](docs/USAGE.md) for every command.

## Running the tests

~~~bash
rake test
~~~

Expected result: 41 runs, 98 assertions, 0 failures. Without Rake:
`ruby -Ilib -Itest -e 'Dir["test/test_*.rb"].each { |f| require "./#{f}" }'`

## Limitations and next steps

* One JSON file, no locking, so it is meant for one person at a time
* Times have no time zones and sessions cannot span midnight
* No way yet to edit or delete a session or participant from the CLI
* Ideas: cancel/withdraw command, waiting lists, certificate list for people who attended, iCalendar export
