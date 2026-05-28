import { Link, useLocation } from 'react-router-dom';
import { cn } from '@/lib/utils';
import { Button } from '@/components/ui/button';

const navItems = [
  { label: 'Dashboard', path: '/dashboard' },
  { label: 'Patients', path: '/patients' },
  { label: 'Alerts', path: '/alerts' },
  { label: 'Rules', path: '/rules' },
  { label: 'Encounters', path: '/encounters' },
  { label: 'Medications', path: '/medications' },
  { label: 'Guidelines', path: '/guidelines' },
];

interface LayoutProps {
  children: React.ReactNode;
}

export function Layout({ children }: LayoutProps) {
  const location = useLocation();

  return (
    <div className="flex h-screen bg-background">
      {/* Sidebar */}
      <aside className="flex w-64 flex-col border-r bg-card">
        <div className="border-b px-4 py-4">
          <h1 className="text-lg font-bold text-primary">CDSS</h1>
          <p className="text-xs text-muted-foreground">Clinical Decision Support</p>
        </div>
        <nav className="flex-1 overflow-y-auto p-2">
          {navItems.map((item) => (
            <Link key={item.path} to={item.path}>
              <Button
                variant={location.pathname === item.path ? 'secondary' : 'ghost'}
                className={cn('w-full justify-start', location.pathname === item.path && 'bg-secondary')}
              >
                {item.label}
              </Button>
            </Link>
          ))}
        </nav>
        <div className="border-t p-4">
          <p className="text-xs text-muted-foreground">CDSS Frontend Shell v1.0.0</p>
        </div>
      </aside>
      {/* Main content */}
      <main className="flex flex-1 flex-col overflow-hidden">
        <header className="flex items-center justify-between border-b bg-card px-6 py-3">
          <h2 className="font-semibold">Clinical Decision Support System</h2>
          <div className="flex items-center gap-4">
            <span className="text-sm text-muted-foreground">Logged in</span>
            <Button variant="outline" size="sm">Logout</Button>
          </div>
        </header>
        <div className="flex-1 overflow-y-auto p-6">{children}</div>
      </main>
    </div>
  );
}