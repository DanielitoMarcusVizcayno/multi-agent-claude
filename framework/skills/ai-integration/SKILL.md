---
name: ai-integration
description: "Design and build features that use AI models. Use for LLM or model integration, local or hosted inference, retrieval, tool use, structured output, evaluation, cost, latency, privacy, and failure handling."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# AI Integration

## When to use

Use this skill when:

- A feature depends on a language model or other machine learning model.
- Model choice, hosting, or evaluation needs deciding.

Do not use it when:

- The task is only about wording a prompt. Use prompt-engineering.

## Objectives

- Integrate the model as an unreliable component with defined failure behavior.
- Choose hosting and model by the project's real constraints.
- Make quality measurable with an evaluation set.

## Prerequisites

- The task the model must perform and how success is judged.
- Constraints: privacy, offline or air-gapped operation, hardware, budget, latency.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Define the task, the inputs and outputs, and what a good result is. Confirm a model is the right tool rather than ordinary code.
2. Decide where inference runs from the constraints: on device, on a local server, or through a hosted API. For air-gapped or privacy-bound projects use local inference only and never add a hosted API without approval.
3. Choose the model by fit to task, hardware, license, and cost. Verify model names, context limits, and API parameters in primary documentation. Never invent them.
4. Put the model behind a small interface so it can be swapped.
5. Define the output contract. Request structured output where possible and validate every response before use.
6. Treat model output as untrusted input: validate, escape, and never execute or act on it without checks. Guard against prompt injection from user content and retrieved documents.
7. If retrieval is used, define the sources, chunking, indexing, and how retrieved text is separated from instructions.
8. If the model can call tools, give it the minimum set, validate arguments, and require confirmation for destructive actions.
9. Handle failure: timeouts, retries with limits, rate limits, malformed output, refusals, and a fallback the user can understand.
10. Protect data: send the minimum needed, keep secrets out of prompts, and follow the project's rules on logging model inputs and outputs.
11. Build a small evaluation set of representative and adversarial cases with expected outcomes. Run it before and after changes.
12. Measure latency and cost per request and set limits.

## Quality standards

- The feature degrades gracefully when the model is slow, wrong, or unavailable.
- Model outputs are validated before they affect anything.
- Model identifiers and parameters are verified, not assumed.
- Privacy and hosting constraints are honored.

## Verification

Before reporting the work as complete, confirm:

- The evaluation set was run and results recorded.
- Failure paths were exercised: timeout, malformed output, and unavailable model.
- Any hosted service or network call is listed and approved.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- Integration design or implemented code within the assigned scope.
- Evaluation set and results.
- Notes on model choice, hosting, costs, limits, and data handling.
