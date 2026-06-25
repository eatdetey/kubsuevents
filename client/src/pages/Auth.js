import React, { useContext, useState } from "react";
import { Alert, Button, Container, Form, Row } from "react-bootstrap";
import Card from "react-bootstrap/Card";
import { NavLink, useLocation, useNavigate } from "react-router-dom";
import { EVENT_ROUTE, LOGIN_ROUTE, REGISTRATION_ROUTE } from "../utils/consts";
import { login, registration } from "../http/userAPI";
import { observer } from "mobx-react-lite";
import { Context } from "../index";

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
const PASSWORD_REGEX = /^(?=.*[A-Za-z])(?=.*\d).{8,}$/

const Auth = observer(() => {
    const {user} = useContext(Context)
    const history = useNavigate()
    const location = useLocation()
    const isLogin = location.pathname === LOGIN_ROUTE
    const [email, setEmail] = useState('')
    const [password, setPassword] = useState('')
    const [emailError, setEmailError] = useState('')
    const [passwordError, setPasswordError] = useState('')
    const [formError, setFormError] = useState('')

    const validate = () => {
        let ok = true
        if (!EMAIL_REGEX.test(email)) {
            setEmailError('Введите корректный email, например name@example.com')
            ok = false
        }
        if (!PASSWORD_REGEX.test(password)) {
            setPasswordError('Минимум 8 символов, хотя бы одна буква и одна цифра')
            ok = false
        }
        return ok
    }

    const click = async () => {
        setFormError('')
        if (!isLogin && !validate()) {
            return
        }
        try {
            let data
            if (isLogin) {
                data = await login(email, password);
            } else {
                data = await registration(email, password);
            }
            user.setUser(data)
            user.setIsAuth(true)
            history(EVENT_ROUTE)
        } catch (e) {
            setFormError(e.response?.data?.message || e.message || 'Ошибка авторизации')
        }
    }

  return (
    <Container
        className="d-flex justify-content-center align-items-center"
        style={{height:window.innerHeight-54}}
    >
        <Card style={{width: 600}} className="p-5">
            <h2 className="m-auto">{isLogin ? 'Авторизация' : 'Регистрация'}</h2>
            <Form className="d-flex flex-column" noValidate>
                {formError && (
                    <Alert variant="danger" className="mt-3 mb-0" onClose={() => setFormError('')} dismissible>
                        {formError}
                    </Alert>
                )}
                <Form.Group className="mt-3">
                    <Form.Control
                        placeholder="Введите ваш email"
                        value={email}
                        isInvalid={!!emailError}
                        onChange={e => {
                            setEmail(e.target.value)
                            if (emailError) setEmailError('')
                        }}
                    />
                    <Form.Control.Feedback type="invalid">
                        {emailError}
                    </Form.Control.Feedback>
                </Form.Group>
                <Form.Group className="mt-2">
                    <Form.Control
                        placeholder="Введите ваш пароль"
                        value={password}
                        type="password"
                        isInvalid={!!passwordError}
                        onChange={e => {
                            setPassword(e.target.value)
                            if (passwordError) setPasswordError('')
                        }}
                    />
                    <Form.Control.Feedback type="invalid">
                        {passwordError}
                    </Form.Control.Feedback>
                    {!isLogin && !passwordError && (
                        <Form.Text className="text-muted">
                            Пароль: минимум 8 символов, хотя бы одна буква и одна цифра.
                        </Form.Text>
                    )}
                </Form.Group>
                <Row className="d-flex justify-content-between align-items-center mt-3">
                    {isLogin ? (
                        <div className="col-auto">
                        Нет аккаунта? <NavLink to={REGISTRATION_ROUTE}>Зарегистрироваться</NavLink>
                        </div>
                    ) : (
                        <div className="col-auto">
                        Есть аккаунт? <NavLink to={LOGIN_ROUTE}>Войти</NavLink>
                        </div>
                    )}
                    <div className="col-auto">
                        <Button
                            variant="outline-success"
                            onClick={click}
                        >
                        {isLogin ? 'Войти' : 'Зарегистрироваться'}
                        </Button>
                    </div>
                </Row>
            </Form>
        </Card>
    </Container>
  )

}
)

export default Auth;
