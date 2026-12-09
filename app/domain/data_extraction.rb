# frozen_string_literal: true

#  Copyright (c) 2021, Schweizerischer Sportverband öffentlicher Verkehr. This file is part of
#  hitobito_svse and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_svse.

require "open3"

class DataExtraction
  include FileUtils

  attr_reader :filename

  def initialize(filename, database)
    @filename = filename
    @database = database
  end

  def query(table = nil, field_sql = "*", condition_sql = "")
    raise ArgumentError, "Table needs to be passed" if @query.nil? && table.nil?

    @query = <<~SQL.split("\n").map(&:strip).join(" ").gsub(/\s+/, " ")
      COPY (
        SELECT #{field_sql}
        FROM #{table}
        #{condition_sql}
      ) to stdout with CSV HEADER
    SQL
  end

  def show_query
    puts @query.gsub(/COPY \((.*)\) to stdout with CSV HEADER/, '\1').strip # rubocop:disable Rails/Output
  end

  def dump
    write_file(fetch(@database))
  end

  private

  def fetch(database = @database)
    unless @query
      raise "No Query set, please use #{self.class.name}#query(table, fields, joins) to set one"
    end

    stdout, _status = Open3.capture2(
      "psql", "-h", ENV["PGHOSTNAME"].to_s, "-U", ENV["PGUSERNAME"].to_s, "-c", @query, database
    )
    stdout
  end

  def write_file(data)
    File.write(@filename, data)
  end
end
