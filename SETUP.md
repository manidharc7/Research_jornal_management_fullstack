# Research Paper Management System - Complete Setup Guide

## 🚀 Quick Start

## 📋 Prerequisites

- **Java 17+**
- **Maven 3.6+**
- **MySQL 8.0+**
- **Node.js 16+**
- **npm/yarn**

## 🗄️ Database Setup

1. **Start MySQL server**
2. **Create database:**
   ```sql
   CREATE DATABASE journals;
   ```
3. **Update backend configuration** (already done):
   - Database: `journals`
   - Username: `root`
   - Password: (empty)

## 🔧 Backend Setup

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Build and run:**
   ```bash
   mvn clean install
   mvn spring-boot:run
   ```

3. **Verify backend is running:**
   - API available at: `http://localhost:8080`

## 🎨 Frontend Setup

1. **Navigate to frontend directory:**
   ```bash
   cd frontend
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Start development server:**
   ```bash
   npm run dev
   ```

4. **Access the application:**
   - Frontend: `http://localhost:5173`
   - Backend API: `http://localhost:8080`

## 🔗 Integration

The frontend is now integrated with the backend API:

1. ✅ **API endpoints** connected to Spring Boot backend
2. ✅ **JWT token handling** for authentication
3. ✅ **Real password validation** against backend
4. ✅ **CORS settings** configured for frontend integration

## 🚀 Quick Start Script

Use the provided script to start both servers:

```bash
./start-dev.sh
```

This will:
- Check if MySQL is running
- Start the Spring Boot backend
- Start the React frontend

## 🧪 Testing

### Manual Testing
1. **Create user accounts** through registration
2. **Test paper submission** (Author role)
3. **Test paper review** (Reviewer role)
4. **Test user management** (Admin role)

## 📁 Project Structure

```
project/
├── frontend/          # React + TypeScript + Vite
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   ├── context/
│   │   └── lib/
│   └── package.json
├── backend/           # Spring Boot + MySQL
│   ├── src/main/java/com/researchhub/
│   │   ├── entity/
│   │   ├── repository/
│   │   ├── service/
│   │   ├── controller/
│   │   └── security/
│   └── pom.xml
└── SETUP.md
```

## 🐛 Troubleshooting

### Frontend Issues
- **Blank screen**: Check browser console for errors
- **Build errors**: Run `npm install` and restart dev server
- **CORS errors**: Ensure backend is running on port 8080

### Backend Issues
- **Database connection**: Verify MySQL is running and credentials are correct
- **Port conflicts**: Change port in `application.properties`
- **Build errors**: Check Java version (17+) and Maven installation

### Common Solutions
1. **Clear browser cache** and hard refresh
2. **Restart both frontend and backend** servers
3. **Check database connection** and table creation
4. **Verify all dependencies** are installed

## 🎯 Next Steps

1. **Start both servers** (frontend + backend)
2. **Create user accounts** through registration
3. **Test all functionality**:
   - Paper submission
   - Review assignment
   - User management
   - Statistics dashboard

## 📞 Support

If you encounter issues:
1. Check the terminal output for error messages
2. Verify all prerequisites are installed
3. Ensure both servers are running
4. Check database connectivity

---

**Happy coding! 🚀**
