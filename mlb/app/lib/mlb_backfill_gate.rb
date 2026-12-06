class MlbBackfillGate
  REDIS_KEY = 'mlb:backfill:seasons_remaining'.freeze
  COMPLETED_SEASONS_KEY = 'mlb:backfill:seasons_completed'.freeze

  def self.start!(season_count)
    Sidekiq.redis do |conn|
      conn.set(REDIS_KEY, season_count)
      conn.del(COMPLETED_SEASONS_KEY)
    end
  end

  def self.season_roster_complete!(year:, queue:)
    newly_completed = Sidekiq.redis { |conn| conn.sadd(COMPLETED_SEASONS_KEY, year) }
    return unless newly_completed.positive?

    remaining = Sidekiq.redis { |conn| conn.decr(REDIS_KEY) }
    seed_schedules!(queue: queue) if remaining.zero?
  end

  def self.seed_schedules!(queue:)
    Season.find_each do |season|
      season.teams.find_each { |team| MlbSyncScheduleJob.set(queue: queue).perform_later(season.year, team.abbr) }
    end
  end
end
