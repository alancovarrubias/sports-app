class MlbBackfillGate
  REDIS_KEY = 'mlb:backfill:seasons_remaining'.freeze

  def self.start!(season_count)
    Sidekiq.redis { |conn| conn.set(REDIS_KEY, season_count) }
  end

  def self.season_roster_complete!(queue:)
    remaining = Sidekiq.redis { |conn| conn.decr(REDIS_KEY) }
    seed_schedules!(queue: queue) if remaining.zero?
  end

  def self.seed_schedules!(queue:)
    Season.find_each do |season|
      season.teams.find_each { |team| MlbSyncScheduleJob.set(queue: queue).perform_later(season.year, team.abbr) }
    end
  end
end
