import React, { useContext } from 'react';
import { Navigate } from 'react-router-dom';
import { observer } from 'mobx-react-lite';
import { Context } from '..';
import { ROLE_HIERARCHY, LOGIN_ROUTE, EVENT_ROUTE } from './consts';

export const useHasRole = (...allowedRoles) => {
  const { user } = useContext(Context);
  if (!user.isAuth) return false;
  return allowedRoles.includes(user.role);
};

export const useHasMinRole = (minRole) => {
  const { user } = useContext(Context);
  if (!user.isAuth) return false;
  const min = ROLE_HIERARCHY[minRole];
  const have = ROLE_HIERARCHY[user.role];
  return have !== undefined && have >= min;
};

export const RequireRole = observer(({
  roles,
  minRole,
  children,
  unauthRedirect = LOGIN_ROUTE,
  forbiddenRedirect = EVENT_ROUTE,
}) => {
  const { user } = useContext(Context);
  if (!user.isAuth) return <Navigate to={unauthRedirect} replace />;
  let allowed;
  if (roles) {
    allowed = roles.includes(user.role);
  } else if (minRole) {
    const have = ROLE_HIERARCHY[user.role];
    const min = ROLE_HIERARCHY[minRole];
    allowed = have !== undefined && min !== undefined && have >= min;
  } else {
    allowed = true;
  }
  if (!allowed) return <Navigate to={forbiddenRedirect} replace />;
  return children;
});
