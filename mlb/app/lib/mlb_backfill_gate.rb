class MlbBackfillGate
  COMPLETED_SEASONS_KEY = 'mlb:backfill:seasons_completed'.freeze

  def self.start!
    Sidekiq.redis { |conn| conn.del(COMPLETED_SEASONS_KEY) }
  end

  def self.season_roster_complete!(year:, queue:)
    newly_completed = Sidekiq.redis { |conn| conn.sadd(COMPLETED_SEASONS_KEY, year) }
    return unless newly_completed.positive?

    seed_season_schedules!(year: year, queue: queue)
  end

  def self.seed_season_schedules!(year:, queue:)
    season = Season.find_by!(year: year)
    season.teams.find_each { |team| MlbSyncScheduleJob.set(queue: queue).perform_later(season.year, team.abbr) }
  end

  def self.seed_schedules!(queue:)
    Season.find_each { |season| seed_season_schedules!(year: season.year, queue: queue) }
  end
end
