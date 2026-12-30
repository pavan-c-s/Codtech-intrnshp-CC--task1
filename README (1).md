# Cloud Monitoring Dashboard (Google Cloud)

## Objective
Monitor a virtual machine and send an email when CPU usage is high.

## Components
- Compute Engine VM (`monitor-vm`)
- Cloud Monitoring dashboard: CPU, network received, network sent, disk write
- Alert policy: CPU above 70% for 1 minute, with email notification

## Deploy
1. Upload `deploy.sh`, `dashboard.json` and `alert.json` to Cloud Shell.
2. Run `bash deploy.sh` and enter your email. Type `y` if asked to install a component.

## Test
1. Compute Engine > VM instances > SSH into `monitor-vm`.
2. Run `stress-ng --cpu 0 --timeout 600s`
3. Watch the dashboard and check your email after several minutes.

## Screenshots to capture
1. VM running
2. Dashboard before the test
3. Alert policy
4. CPU spike on the dashboard
5. Alert incident or email

## Results
- Peak CPU: 96%
- Time until the alert arrived: 2 minutes

## Clean up
Delete the VM: `gcloud compute instances delete monitor-vm --zone=asia-south1-a`
Then delete the dashboard and alert policy in Monitoring.
