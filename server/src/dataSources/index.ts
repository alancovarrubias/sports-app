import AuthApi from "./authApi";
import NbaApi from "./nbaApi";
import MlbApi from "./mlbApi";
import FootballApi from "./footballApi";

export interface DataSources {
  authApi: AuthApi;
  nbaApi: NbaApi;
  mlbApi: MlbApi;
  footballApi: FootballApi;
}
const dataSources: DataSources = {
  authApi: new AuthApi(),
  nbaApi: new NbaApi(),
  mlbApi: new MlbApi(),
  footballApi: new FootballApi(),
};

export default dataSources;
