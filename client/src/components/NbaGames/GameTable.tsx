import React from 'react'

const GameTable = ({ games }): JSX.Element => {
  return (
    <div className="table-container">
      <table>
        <thead>
          <tr>
            <th>DATE</th>
            <th>AWAY TEAM</th>
            <th>HOME TEAM</th>
          </tr>
        </thead>
        <tbody>
          {games.map((game) => (
            <tr key={game.id}>
              <td>{game.date}</td>
              <td>{game.awayTeam?.name}</td>
              <td>{game.homeTeam?.name}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

export default GameTable
