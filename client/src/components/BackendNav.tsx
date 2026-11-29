import React, { useContext } from 'react'
import { Link } from 'react-router-dom'
import { Paths } from 'app/const'
import { UserDispatchContext } from 'app/contexts/UserContext'
import { logoutAction } from 'app/actions/userActions'

const BackendNav = (): JSX.Element => {
  const dispatch = useContext(UserDispatchContext)

  return (
    <nav className="backend-nav">
      <Link to={Paths.Games}>Football</Link>
      <Link to={Paths.NbaGames}>NBA</Link>
      <Link to={Paths.MlbGames}>MLB</Link>
      <button type="button" onClick={() => dispatch(logoutAction())}>Logout</button>
    </nav>
  )
}

export default BackendNav
