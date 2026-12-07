import fetch from "node-fetch";

const buildMlbUrl = (path) => "http://mlb:3002" + path;

const unwrapJsonApi = (resource) => ({
  id: resource.id,
  ...resource.attributes,
});

export default class MlbApi {
  fetchSeasons = async () => {
    const res = await fetch(buildMlbUrl("/seasons"));
    const { data } = await res.json();
    return data.map(unwrapJsonApi);
  };
  fetchGames = async (seasonId) => {
    const res = await fetch(buildMlbUrl(`/seasons/${seasonId}/games?team=1`));
    const { data } = await res.json();
    return data.map(unwrapJsonApi);
  };
}
