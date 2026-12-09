# frozen_string_literal: true

#  Copyright (c) 2021, Schweizerischer Sportverband öffentlicher Verkehr. This file is part of
#  hitobito_svse and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_svse.

require "spec_helper"

describe DataExtraction do
  subject(:extraction) { DataExtraction.new("out.csv", "postgres") }

  before do
    extraction.query("people", "id, email", "WHERE id > 1")
    allow(Open3).to receive(:capture2).and_return(["csv output", instance_double(Process::Status)])
  end

  it "passes the query to psql as one argument, without a shell" do
    extraction.send(:fetch)

    expect(Open3).to have_received(:capture2).with(
      "psql", "-h", ENV["PGHOSTNAME"].to_s, "-U", ENV["PGUSERNAME"].to_s,
      "-c", a_string_including("SELECT id, email", "FROM people", "WHERE id > 1"),
      "postgres"
    )
  end

  it "returns the output of psql" do
    expect(extraction.send(:fetch)).to eq("csv output")
  end
end
