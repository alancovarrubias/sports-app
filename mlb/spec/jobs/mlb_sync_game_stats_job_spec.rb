require 'rails_helper'

RSpec.describe MlbSyncGameStatsJob, type: :job do
  include ActiveJob::TestHelper

  let!(:season) { FactoryBot.create(:season, year: 2023) }
  let!(:home_team) { FactoryBot.create(:team, season: season, abbr: 'NYY') }
  let!(:away_team) { FactoryBot.create(:team, season: season, abbr: 'BOS') }
  let!(:game) { FactoryBot.create(:game, season: season, home_team: home_team, away_team: away_team, num: 0) }
  let!(:home_player) { FactoryBot.create(:player, season: season, team: home_team, abbr: 'judgeaa01', name: 'Aaron Judge', position: 'RF') }
  let!(:away_player) { FactoryBot.create(:player, season: season, team: away_team, abbr: 'deversra01', name: 'Rafael Devers') }
  let(:plays) do
    [
      { rob: '', pitch_count: '3', run_out: '', at_bat: 'NYY', batter: 'Aaron Judge', pitcher: 'Chris Sale', text: 'Fly Ball' },
      { rob: '', pitch_count: '2', run_out: '', at_bat: 'BOS', batter: 'Rafael Devers', pitcher: 'Gerrit Cole', text: 'Ground Ball' }
    ]
  end
  let(:stats_data) do
    {
      plays: plays,
      away_player_stats: [{ stat_type: 'Batting', name: 'Rafael Devers', abbr: 'deversra01', h: 2 }],
      home_player_stats: [{ stat_type: 'Batting', name: 'Aaron Judge', abbr: 'judgeaa01', h: 3 }],
      away_team_stats: [
        { stat_type: 'Batting', h: 8 },
        { stat_type: 'Pitching', ip: 9.0 }
      ],
      home_team_stats: [
        { stat_type: 'Batting', h: 10 },
        { stat_type: 'Pitching', ip: 9.0 }
      ]
    }
  end

  before { allow(Crawler).to receive(:stats).and_return(stats_data) }

  after { clear_enqueued_jobs }

  it 'persists a batting and pitching stat for each team, and a batting stat for each player row' do
    expect { described_class.perform_now(game.id) }
      .to change(BattingStat, :count).by(4)
      .and change(PitchingStat, :count).by(2)
  end

  it "re-syncs the missing player's team and raises, instead of silently creating a player" do
    away_player.destroy!

    expect { described_class.perform_now(game.id) }.to raise_error(ActiveRecord::RecordNotFound)
    expect(MlbSyncRosterJob).to have_been_enqueued.with(2023, ['BOS'])
  end

  it "doesn't touch the player's position -- that's only ever set at roster creation" do
    expect { described_class.perform_now(game.id) }.not_to change { home_player.reload.position }
  end

  it 'derives each player\'s batted-ball-type counts from the play-by-play text' do
    described_class.perform_now(game.id)

    judge_stat = BattingStat.find_by!(model: home_team.players.find_by!(abbr: 'judgeaa01'))
    expect(judge_stat).to have_attributes(fb: 1, gb: 0, ld: 0)

    devers_stat = BattingStat.find_by!(model: away_team.players.find_by!(abbr: 'deversra01'))
    expect(devers_stat).to have_attributes(fb: 0, gb: 1, ld: 0)
  end

  it 'aggregates batted-ball-type counts at the team level, keyed by the batting team for BattingStat' do
    described_class.perform_now(game.id)

    home_batting = BattingStat.find_by!(model: home_team)
    expect(home_batting).to have_attributes(fb: 1, gb: 0)

    away_batting = BattingStat.find_by!(model: away_team)
    expect(away_batting).to have_attributes(fb: 0, gb: 1)
  end

  it 'aggregates batted-ball-type counts at the team level, keyed by the pitching team for PitchingStat' do
    described_class.perform_now(game.id)

    # Play 1: NYY batting (fb), BOS pitching -- Play 2: BOS batting (gb), NYY pitching.
    home_pitching = PitchingStat.find_by!(model: home_team)
    expect(home_pitching).to have_attributes(fb: 0, gb: 1)

    away_pitching = PitchingStat.find_by!(model: away_team)
    expect(away_pitching).to have_attributes(fb: 1, gb: 0)
  end
end
