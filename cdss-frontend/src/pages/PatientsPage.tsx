import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Button } from '@/components/ui/button';

export function PatientsPage() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-bold">Patients</h2>
          <p className="text-muted-foreground">Patient records and medical history</p>
        </div>
        <Button>+ Add Patient</Button>
      </div>
      <Card>
        <CardHeader>
          <CardTitle>Patient Search</CardTitle>
          <CardDescription>Search by MRN, name, or date of birth</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex gap-2">
            <Input placeholder="Search patients…" className="flex-1" />
            <Button variant="secondary">Search</Button>
          </div>
          <p className="text-sm text-muted-foreground">Patient list will render here once the clinical service is running.</p>
        </CardContent>
      </Card>
    </div>
  );
}