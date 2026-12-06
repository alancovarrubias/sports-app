require 'rails_helper'

RSpec.describe MlbBackfillGate do
  include ActiveJob::TestHelper

  let!(:season_a) { FactoryBot.create(:season, year: 2022) }
  let!(:season_b) { FactoryBot.create(:season, year: 2023) }
  let!(:team_a) { FactoryBot.create(:team, season: season_a, abbr: 'NYY') }
  let!(:team_b) { FactoryBot.create(:team, season: season_b, abbr: 'BOS') }

  after do
    Sidekiq.redis do |conn|
      conn.del(described_class::REDIS_KEY)
      conn.del(described_class::COMPLETED_SEASONS_KEY)
    end
    clear_enqueued_jobs
  end

  describe '.season_roster_complete!' do
    it "doesn't seed schedules until every season has checked in" do
      described_class.start!(2)
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')

      expect(MlbSyncScheduleJob).not_to have_been_enqueued
    end

    it 'seeds a schedule sync for every team in every season once the last one checks in' do
      described_class.start!(2)
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')
      described_class.season_roster_complete!(year: 2023, queue: 'backfill')

      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2022, 'NYY')
      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2023, 'BOS')
    end

    it 'ignores a duplicate check-in for a season that already completed, instead of double-decrementing' do
      described_class.start!(2)
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')

      expect(MlbSyncScheduleJob).not_to have_been_enqueued
    end
  end

  describe '.seed_schedules!' do
    it 'enqueues a schedule sync for every team in every season, regardless of the countdown' do
      described_class.seed_schedules!(queue: 'backfill')

      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2022, 'NYY')
      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2023, 'BOS')
    end
  end
end
