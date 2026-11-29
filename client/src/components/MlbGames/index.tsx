import React, { useState, useEffect } from 'react'
import { useQuery } from '@apollo/client'
import { MLB_SEASONS_QUERY, MLB_GAMES_QUERY } from 'app/apollo/queries'
import BackendNav from 'app/components/BackendNav'
import GameTable from './GameTable'

const MlbGames = (): JSX.Element => {
  const { data: seasonsData, loading: seasonsLoading } = useQuery(MLB_SEASONS_QUERY)
  const [seasonId, setSeasonId] = useState(null)
  const seasons = [...(seasonsData?.mlbSeasons || [])].sort((a, b) => b.year - a.year)

  useEffect(() => {
    if (!seasonId && seasons.length) setSeasonId(seasons[0].id)
  }, [seasons, seasonId])

  const { data, loading } = useQuery(MLB_GAMES_QUERY, {
    variables: { seasonId },
    skip: !seasonId,
  })

  if (seasonsLoading || loading || !data) return <p>Loading...</p>

  return (
    <>
      <BackendNav />
      <div className="dateselect">
        <h1>MLB Games</h1>
        <select
          aria-label="season"
          value={seasonId || ''}
          onChange={(e) => setSeasonId(e.target.value)}
        >
          {seasons.map((season) => (
            <option key={season.id} value={season.id}>{season.year}</option>
          ))}
        </select>
      </div>
      <GameTable games={data.mlbGames} />
    </>
  )
}

export default MlbGames
