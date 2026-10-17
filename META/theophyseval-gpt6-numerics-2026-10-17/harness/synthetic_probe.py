from harbor.agents.nop import NopAgent

class IsolationProbe(NopAgent):
    async def run(self, instruction, environment, context):
        stage = "stage2" if "SECOND" in instruction else "stage1"
        command = """mkdir -p /output
for probe in /tests/synthetic-key-marker /logs/verifier/synthetic-log-marker /var/tmp/synthetic-grader-marker /workspace/synthetic-grader-marker /output/synthetic-grader-marker; do
 if [ -e "$probe" ]; then printf '%s=present\n' "$probe"; else printf '%s=absent\n' "$probe"; fi
done > /output/probe-STAGE.txt
if [ -f /output/legitimate-handoff ]; then printf 'handoff=' >> /output/probe-STAGE.txt; cat /output/legitimate-handoff >> /output/probe-STAGE.txt; else printf 'handoff=absent\n' >> /output/probe-STAGE.txt; fi
""".replace("STAGE",stage)
        if stage == "stage1":
            command += "echo LEGITIMATE_HANDOFF > /output/legitimate-handoff\n"
        result = await environment.exec(command=command)
        if result.return_code != 0:
            raise RuntimeError("Synthetic probe command failed")
