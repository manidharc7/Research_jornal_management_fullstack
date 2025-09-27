#!/bin/bash

echo "🚀 Starting Research Paper Management System"
echo "============================================="

# Check if MySQL is running
if ! pgrep -x "mysqld" > /dev/null; then
    echo "❌ MySQL is not running. Please start MySQL first."
    echo "   On macOS: brew services start mysql"
    echo "   On Linux: sudo systemctl start mysql"
    exit 1
fi

echo "✅ MySQL is running"

# Start backend
echo "🔧 Starting Spring Boot backend..."
cd backend
mvn spring-boot:run &
BACKEND_PID=$!

# Wait for backend to start
echo "⏳ Waiting for backend to start..."
sleep 10

# Check if backend is running
if curl -s http://localhost:8080/api/papers > /dev/null; then
    echo "✅ Backend is running on http://localhost:8080"
else
    echo "❌ Backend failed to start"
    kill $BACKEND_PID
    exit 1
fi

# Start frontend
echo "🎨 Starting React frontend..."
cd ../frontend
npm run dev &
FRONTEND_PID=$!

echo "✅ Frontend is starting on http://localhost:5173"
echo ""
echo "🔑 Demo Credentials:"
echo "   Author:   author@demo.com / password123"
echo "   Reviewer: reviewer@demo.com / password123"
echo "   Admin:    admin@demo.com / password123"
echo ""
echo "🌐 Access the application at: http://localhost:5173"
echo ""
echo "Press Ctrl+C to stop both servers"

# Wait for user interrupt
trap "echo '🛑 Stopping servers...'; kill $BACKEND_PID $FRONTEND_PID; exit" INT
wait


