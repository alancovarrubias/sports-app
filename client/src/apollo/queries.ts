import { gql } from '@apollo/client';
import { GAME_DATA, NBA_GAME_DATA, MLB_GAME_DATA } from './fragments';

export const LOGIN_MUTATION = gql`
  mutation LoginUs($email: String!, $password: String!) {
    login(email: $email, password: $password) {
      user {
        email
      }
      token
    }
  }
`;

export const GAME_UPDATED_SUBSCRIPTION = gql`
  subscription OnGameUpdated {
    updatedGame {
      ...GameData
    }
  }
  ${GAME_DATA}
`;

export const GAMES_QUERY = gql`
  query Games($date: String!) {
    games(date: $date) {
      ...GameData
    }
  }
  ${GAME_DATA}
`

export const NBA_SEASONS_QUERY = gql`
  query NbaSeasons {
    nbaSeasons {
      id
      year
    }
  }
`

export const NBA_GAMES_QUERY = gql`
  query NbaGames($seasonId: ID!) {
    nbaGames(seasonId: $seasonId) {
      ...NbaGameData
    }
  }
  ${NBA_GAME_DATA}
`

export const MLB_SEASONS_QUERY = gql`
  query MlbSeasons {
    mlbSeasons {
      id
      year
    }
  }
`

export const MLB_GAMES_QUERY = gql`
  query MlbGames($seasonId: ID!) {
    mlbGames(seasonId: $seasonId) {
      ...MlbGameData
    }
  }
  ${MLB_GAME_DATA}
`