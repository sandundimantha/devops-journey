# Learn DevOps with your CloudPulse API

Plan for four weeks, two sessions per week, 25-45 minutes each. Start with session 1 today. Use PowerShell in F:\devops-practice for every command unless marked YAML. Keep a short log after each lab with your prediction, actual result and one thing you learned.

Your goal is to ship a small change, catch a broken version before release and recover from a bad release locally. No cloud account or paid resources are needed.

## Week 1 | Understand what you run

### [ ] 1. Follow a request through your API

A process is a running program. A port tells your computer which listening program should receive a request. Open [index.js](../index.js) and predict the JSON returned by each route.

1. In terminal A, start the process. If Express is missing, run `npm.cmd ci` first to rebuild dependencies from the lockfile.

```powershell
npm.cmd start
```

2. Leave A running. In terminal B run these commands.

```powershell
Invoke-RestMethod http://localhost:8080/
Invoke-RestMethod http://localhost:8080/health
curl.exe -i http://localhost:8080/missing
```

3. Expect CloudPulse API, then healthy, then HTTP 404. Stop A with Ctrl+C and retry the health request. A connection error means no process answered on that port. A 404 means a server answered and could not find that route.

**Checkpoint** Explain the difference in your own words. Bonus challenge: in A run `$env:PORT = '9090'`, restart and check port 9090. Stop the app and run `Remove-Item Env:PORT` in A to restore the default.

### [ ] 2. Make a change you can review

Git branches let you work on a change separately. A commit records a snapshot of the files you stage.

```powershell
git status --short
git log -3 --oneline
git switch -c practice/cloudpulse
```

Keep any existing work separate. In index.js add this route above the line starting with `if (require.main`.

```js
app.get('/version', (req, res) => {
  res.json({ version: require('./package.json').version });
});
```

Restart the app and check `Invoke-RestMethod http://localhost:8080/version` in B. Stop the app. Review the diff and stage only your route using the interactive prompt.

```powershell
git diff -- index.js
git add -p index.js
git diff --cached
git commit -m "Expose package version through the API"
```

**Checkpoint** Confirm the result matches package.json (currently 1.0.0). Record the short commit ID from `git log -1 --oneline`.

## Week 2 | Make failures visible

### [ ] 3. Prove your tests catch a bug

Run these separately and compare the test counts.

```powershell
npm.cmd test
node --test course/health-example.cjs
```

The original command discovers zero tests. The [example](health-example.cjs) explicitly starts your exported app on an available port, sends a real request and checks both the HTTP status and JSON. Make it discoverable by copying it into a test directory once.

```powershell
New-Item -ItemType Directory -Force test
Copy-Item course/health-example.cjs test/health.test.cjs
npm.cmd test
```

In the copy change the expected value from healthy to broken. Run again and read the expected and actual values. Restore healthy. Duplicate the test block and adapt its title, path and expected body for /version. Use `{ version: require('../package.json').version }`.

**Checkpoint** See one deliberate failure followed by two passes. Commit the test file. Why could a check for HTTP 200 alone miss this bug?

### [ ] 4. Package the same app in Docker

Start Docker Desktop. An image is the packaged program. A container runs a particular image. Read [Dockerfile](../Dockerfile) from top to bottom. It currently has one FROM instruction, so this is a single-stage build despite the README description.

```powershell
docker build -t cloudpulse:good .
docker run -d --name pulse-lab -p 127.0.0.1:8081:8080 cloudpulse:good
docker logs pulse-lab
Invoke-RestMethod http://localhost:8081/version
docker rm -f pulse-lab
```

The host uses 8081 and Express listens on 8080 inside the container. If startup takes time, check the logs and retry. As an experiment, replace the Dockerfile install command with `RUN npm ci --omit=dev` to install from the lockfile. Build twice and look for cached steps. Commit after verifying the new image.

**Checkpoint** Explain why copying the two package files before the source helps when only index.js changes.

## Week 3 | Automate verification and trace delivery

### [ ] 5. Improve continuous integration (CI)

Read [ci-pipeline.yml](../.github/workflows/ci-pipeline.yml). It builds an image and checks two URLs. Add the following steps after checkout, aligned with the other step entries. The runner uses a Linux shell.

```yaml
      - name: Set up Node
        uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: npm
      - name: Install and test
        run: |
          npm ci
          npm test
```

This uses the Node major version on your PC. The Dockerfile uses 20. Record this difference for a future runtime alignment exercise. Add a third curl check for /version beside the existing checks. Run the tests locally and review `git diff`. Commit the workflow.

**Checkpoint** Describe which step detects wrong JSON and which detects an image that cannot start. Explain why cleanup uses always(). Optional remote practice after session 6: open a pull request targeting main and inspect the Actions log. Verify cloud triggers before pushing.

### [ ] 6. Trace continuous delivery (CD) without deploying

Read [cloudbuild.yaml](../cloudbuild.yaml). Draw three boxes on paper.

1. Build a Docker image. Substitute an imaginary project ID and short commit ID in the image name.
2. Push it to Artifact Registry. Underline the part identifying the version.
3. Deploy it to Cloud Run. Find the service name, region and flag requesting public access.

Compare this with GitHub Actions. The files alone do not show which Cloud Build triggers exist or whether deployment waits for CI. A real deployment can incur costs and expose the service publicly. Keep this exercise local.

**Checkpoint** Write a release rule requiring tests and container checks to succeed before deployment. Identify where you would check trigger settings before a push. Your diagram should end at cloudpulse-service in us-central1.

## Week 4 | Operate and recover

### [ ] 7. Diagnose an outage

Simulate a configuration mistake using the good image from session 4.

```powershell
docker run -d --name pulse-debug -e PORT=9090 -p 127.0.0.1:8082:8080 cloudpulse:good
curl.exe -i http://localhost:8082/health
docker ps --filter name=pulse-debug
docker logs pulse-debug
docker port pulse-debug
```

Compare the listening port in the logs with the destination port in the mapping. Predict the fix before reading on.

<details>
<summary>Show recovery commands</summary>

```powershell
docker rm -f pulse-debug
docker run -d --name pulse-debug -e PORT=9090 -p 127.0.0.1:8082:9090 cloudpulse:good
docker logs pulse-debug
curl.exe -i http://localhost:8082/health
docker rm -f pulse-debug
```

Wait for the startup log before checking health and removing the container.

</details>

**Checkpoint** Write a four-line incident report covering symptom, evidence, cause and fix. Explain how a running container can still be unreachable.

### [ ] 8. Final project — release and roll back locally

Add a /ready endpoint returning HTTP 200 and `{ ready: true }`. This simple service has no database to check. If you add one later, decide whether it must be available before serving traffic.

1. Write a test first. Capture the failure, implement the route, then pass all three tests.
2. Add /ready to the workflow smoke checks. Review and commit your changes.
3. Build a candidate tagged with the commit ID. Keep cloudpulse:good available for recovery.

```powershell
$revision = git rev-parse --short HEAD
docker build -t "cloudpulse:$revision" .
docker run -d --name pulse-release -p 127.0.0.1:8083:8080 "cloudpulse:$revision"
docker logs pulse-release
```

4. Check /health and /ready on port 8083. Pretend the release needs to be withdrawn. Replace the candidate with the known good image.

```powershell
docker rm -f pulse-release
docker run -d --name pulse-release -p 127.0.0.1:8083:8080 cloudpulse:good
docker logs pulse-release
```

5. Once started, confirm /health still returns healthy and /ready now returns 404. Clean up with `docker rm -f pulse-release`.

**Portfolio evidence** Save the commit ID, passing test output, delivery diagram, incident report and before/after HTTP responses in a short Markdown report. You finish when you can explain how each piece of evidence helped you decide whether a release worked.
