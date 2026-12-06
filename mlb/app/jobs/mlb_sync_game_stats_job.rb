class MlbSyncGameStatsJob < ApplicationJob
  queue_as :default

  def perform(game_id)
    @game = Game.find(game_id)
    stats_data = Crawler.stats(game_url: @game.url)
    @store = Database::Builder::PlayStore.new(stats_data, @game)

    build_team_stats(:away_team, stats_data[:away_team_stats])
    build_team_stats(:home_team, stats_data[:home_team_stats])
    build_player_stats(:away_team, stats_data[:away_player_stats])
    build_player_stats(:home_team, stats_data[:home_player_stats])
  end

  private

  def build_team_stats(side, stats)
    team = @game.send(side)
    stats.each { |stat_data| persist_stat(team, team.abbr, stat_data) }
  end

  def build_player_stats(side, stats)
    team = @game.send(side)
    stats.each do |stat_data|
      player = find_synced_player(team, stat_data[:abbr])
      persist_stat(player, player.name, stat_data)
    end
  end

  # Backstop: schedule/stats sync is only ever seeded after the roster phase
  # has fully drained (see lib/tasks/backfill.rake), so this shouldn't fire in
  # normal operation. If it does -- the roster phase was kicked off too early,
  # or a team's roster was wiped -- re-sync just this team and let Sidekiq's
  # normal retry/backoff bring this job back once it lands.
  def find_synced_player(team, abbr)
    player = team.players.find_by(abbr: abbr)
    return player if player

    MlbSyncRosterJob.set(queue: queue_name).perform_later(@game.season.year, [team.abbr])
    raise ActiveRecord::RecordNotFound, "Player #{abbr} not synced yet for team #{team.abbr}"
  end

  # PlayStore keys its hit-type map by player *name* (matching the
  # batter/pitcher names recorded in play-by-play text) and by team *abbr*
  # for team-level aggregation.
  def persist_stat(model, hit_type_key, stat_data)
    stat_type = stat_data[:stat_type]
    model_class = stat_type == 'Pitching' ? PitchingStat : BattingStat
    hit_types = @store.get_hit_types(stat_type, hit_type_key)

    attrs = stat_data.except(:stat_type, :name, :abbr, :position)
    attrs = attrs.merge(hit_types) if hit_types

    stat = model_class.find_or_create_by!(interval: @game, model: model)
    stat.update!(attrs)
  end
end
