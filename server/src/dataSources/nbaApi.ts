import fetch from "node-fetch";

const buildNbaUrl = (path) => "http://nba:3001" + path;

const unwrapJsonApi = (resource) => ({
  id: resource.id,
  ...resource.attributes,
});

export default class NbaApi {
  fetchSeasons = async () => {
    const res = await fetch(buildNbaUrl("/seasons"));
    const { data } = await res.json();
    return data.map(unwrapJsonApi);
  };
  fetchGames = async (seasonId) => {
    const res = await fetch(buildNbaUrl(`/seasons/${seasonId}/games`));
    const { data } = await res.json();
    return data.map(unwrapJsonApi);
  };
}
