# Research Paper Management System - Frontend

This is the frontend repository for the Research Paper Management System built with React, TypeScript, and Tailwind CSS.

## 🚀 Features

- **User Authentication** - Login/Register with role-based access
- **Paper Management** - Submit, view, and manage research papers
- **Review System** - Assign and submit paper reviews
- **Admin Dashboard** - User and paper management
- **Real-time Notifications** - Toast notifications for user feedback
- **Responsive Design** - Mobile-friendly interface

## 🛠️ Tech Stack

- **React 18** - Frontend framework
- **TypeScript** - Type safety
- **Vite** - Build tool
- **Tailwind CSS** - Styling
- **React Router** - Navigation
- **Lucide React** - Icons
- **Context API** - State management

## 📦 Installation

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

## 🐳 Docker

```bash
# Build Docker image
docker build -t research-paper-frontend .

# Run container
docker run -p 80:80 research-paper-frontend
```

## 🚀 Deployment

This frontend is automatically deployed to AWS ECS using GitHub Actions when you push to the main branch.

### Prerequisites

- AWS ECR repository: `research-paper-frontend`
- AWS ECS cluster: `research-paper-management-cluster`
- AWS ECS service: `research-paper-frontend-service`

### GitHub Secrets Required

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`

## 📁 Project Structure

```
src/
├── components/          # Reusable UI components
├── pages/              # Page components
│   ├── admin/          # Admin pages
│   ├── author/         # Author pages
│   └── reviewer/       # Reviewer pages
├── context/            # React Context providers
├── lib/                # Utility functions and services
├── types/              # TypeScript type definitions
└── App.tsx             # Main application component
```

## 🔧 Configuration

The frontend connects to the backend API. Update the API URL in:

```typescript
// src/lib/api.ts
const API_BASE_URL = 'http://your-backend-url/api';
```

## 📝 Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run preview` - Preview production build
- `npm run lint` - Run ESLint
- `npm run type-check` - Run TypeScript compiler

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License.
