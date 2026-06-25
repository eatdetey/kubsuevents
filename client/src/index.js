import React, { createContext } from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';
import UserEvent from './store/UserEvent';
import Events from './store/Events';
import 'react-toastify/dist/ReactToastify.css';
import { ToastContainer } from 'react-toastify';
import 'leaflet/dist/leaflet.css';
import './index.css'
import News from './store/News';
import Crosspost from './store/Crosspost';

export const Context = createContext(null);

const rootElement = document.getElementById('root');
const root = ReactDOM.createRoot(rootElement);

root.render(
  <Context.Provider value={{
    user: new UserEvent(),
    events: new Events(),
    news: new News(),
    crosspost: new Crosspost(),
    }}>
    <App />
    <ToastContainer position="top-center" autoClose={2000} hideProgressBar />
  </Context.Provider>
);
