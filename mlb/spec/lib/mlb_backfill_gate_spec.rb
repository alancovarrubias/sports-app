require 'rails_helper'

RSpec.describe MlbBackfillGate do
  include ActiveJob::TestHelper

  let!(:season_a) { FactoryBot.create(:season, year: 2022) }
  let!(:season_b) { FactoryBot.create(:season, year: 2023) }
  let!(:team_a) { FactoryBot.create(:team, season: season_a, abbr: 'NYY') }
  let!(:team_b) { FactoryBot.create(:team, season: season_b, abbr: 'BOS') }

  after do
    Sidekiq.redis { |conn| conn.del(described_class::COMPLETED_SEASONS_KEY) }
    clear_enqueued_jobs
  end

  describe '.season_roster_complete!' do
    it 'seeds a schedule sync for every team in that season as soon as it checks in' do
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')

      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2022, 'NYY')
    end

    it "doesn't touch a different season that hasn't checked in yet" do
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')

      expect(MlbSyncScheduleJob).not_to have_been_enqueued.with(2023, 'BOS')
    end

    it 'ignores a duplicate check-in for a season that already completed, instead of double-seeding' do
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')
      described_class.season_roster_complete!(year: 2022, queue: 'backfill')

      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2022, 'NYY').exactly(1).times
    end
  end

  describe '.seed_schedules!' do
    it 'enqueues a schedule sync for every team in every season' do
      described_class.seed_schedules!(queue: 'backfill')

      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2022, 'NYY')
      expect(MlbSyncScheduleJob).to have_been_enqueued.on_queue('backfill').with(2023, 'BOS')
    end
  end
end
