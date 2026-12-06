namespace :backfill do
  desc 'Seed the roster phase for every season -- MlbSyncTeamsJob fans out the rest of its own roster chain'
  task seed_rosters: :environment do
    (2016..2025).each do |year|
      MlbSyncTeamsJob.set(queue: :backfill).perform_later(year)
    end
  end

  desc "Seed the schedule/stats phase for every team in the DB -- run only once seed_rosters's queue has fully drained"
  task seed_schedules: :environment do
    Season.find_each do |season|
      season.teams.find_each do |team|
        MlbSyncScheduleJob.set(queue: :backfill).perform_later(season.year, team.abbr)
      end
    end
  end
end
