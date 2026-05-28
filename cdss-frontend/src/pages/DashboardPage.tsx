import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';

export function DashboardPage() {
  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold">Dashboard</h2>
        <p className="text-muted-foreground">CDSS clinical overview</p>
      </div>
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm font-medium text-muted-foreground">Active Alerts</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-3xl font-bold">—</div>
            <p className="text-xs text-muted-foreground">Connect gateway to see live data</p>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm font-medium text-muted-foreground">Patients Today</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-3xl font-bold">—</div>
            <p className="text-xs text-muted-foreground">Encounters via clinical service</p>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm font-medium text-muted-foreground">Active Rules</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-3xl font-bold">—</div>
            <p className="text-xs text-muted-foreground">Rule engine service</p>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm font-medium text-muted-foreground">Drug Interactions</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-3xl font-bold">—</div>
            <p className="text-xs text-muted-foreground">RxNorm via drug service</p>
          </CardContent>
        </Card>
      </div>
      <Card>
        <CardHeader>
          <CardTitle>System Status</CardTitle>
        </CardHeader>
        <CardContent className="space-y-2 text-sm">
          <div className="flex justify-between"><span className="text-muted-foreground">Gateway</span><span>8080</span></div>
          <div className="flex justify-between"><span className="text-muted-foreground">User Service</span><span>8081</span></div>
          <div className="flex justify-between"><span className="text-muted-foreground">Clinical Service</span><span>8082</span></div>
          <div className="flex justify-between"><span className="text-muted-foreground">Rule Engine</span><span>8083</span></div>
          <div className="flex justify-between"><span className="text-muted-foreground">Drug Service</span><span>8084</span></div>
          <div className="flex justify-between"><span className="text-muted-foreground">AI Service</span><span>8085</span></div>
          <div className="flex justify-between"><span className="text-muted-foreground">Integration Service</span><span>8086</span></div>
        </CardContent>
      </Card>
    </div>
  );
}