import React from 'react'
import { Link } from 'react-router-dom'
import { Paths } from 'app/const'

const BackendNav = (): JSX.Element => {
  return (
    <nav className="backend-nav">
      <Link to={Paths.Games}>Football</Link>
      <Link to={Paths.NbaGames}>NBA</Link>
      <Link to={Paths.MlbGames}>MLB</Link>
    </nav>
  )
}

export default BackendNav
