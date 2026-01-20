import { useState, useEffect } from 'react'
import axios from 'axios'
import './App.css'

function App() {
    const [users, setUsers] = useState([])
    const [name, setName] = useState('')
    const [email, setEmail] = useState('')

    useEffect(() => {
        fetchUsers()
    }, [])

    const fetchUsers = async () => {
        try {
            const response = await axios.get('http://18.60.107.118:5000/api/users')
            setUsers(response.data)
        } catch (error) {
            console.error('Error fetching users:', error)
        }
    }

    const handleSubmit = async (e) => {
        e.preventDefault()
        try {
            await axios.post('http://18.60.107.118:5000/api/users', { name, email })
            setName('')
            setEmail('')
            fetchUsers()
        } catch (error) {
            console.error('Error adding user:', error)
        }
    }

    return (
        <div className="container">
            <h1>User Management System</h1>

            <div className="card">
                <h2>Add New User</h2>
                <form onSubmit={handleSubmit}>
                    <div className="form-group">
                        <input
                            type="text"
                            placeholder="Name"
                            value={name}
                            onChange={(e) => setName(e.target.value)}
                            required
                        />
                    </div>
                    <div className="form-group">
                        <input
                            type="email"
                            placeholder="Email"
                            value={email}
                            onChange={(e) => setEmail(e.target.value)}
                            required
                        />
                    </div>
                    <button type="submit">Add User</button>
                </form>
            </div>

            <div className="card">
                <h2>User List</h2>
                <div className="user-list">
                    {users.map((user) => (
                        <div key={user.id} className="user-item">
                            <strong>{user.name}</strong> ({user.email})
                        </div>
                    ))}
                </div>
            </div>
        </div>
    )
}

export default App
