namespace :backfill do
  desc 'Seed every season: MlbSyncTeamsJob fans out its own roster chain, then each season\'s schedule/stats ' \
       'phase auto-starts as soon as that season finishes rostering'
  task seed: :environment do
    years = (2016..2025).to_a
    MlbBackfillGate.start!
    years.each { |year| MlbSyncTeamsJob.set(queue: :backfill).perform_later(year) }
  end

  desc 'Manually (re-)seed the schedule/stats phase for every team in the DB -- seed already triggers this ' \
       'automatically once rosters finish; use this only to re-run it by hand'
  task seed_schedules: :environment do
    MlbBackfillGate.seed_schedules!(queue: :backfill)
  end
end
