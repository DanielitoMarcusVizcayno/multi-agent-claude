---
name: prompt-engineering
description: "Write or improve prompts and instructions for AI models. Use for system prompts, agent or skill instructions, few-shot examples, structured output formats, reducing hallucination, or diagnosing unreliable model behavior."
metadata:
  framework: ucdf
  version: "2.0.0"
---

# Prompt Engineering

## When to use

Use this skill when:

- A model's behavior needs to be specified or is inconsistent.
- Instructions for an agent, skill, or automated model call are being written.

Do not use it when:

- The problem is the surrounding system, such as retrieval or validation. Use ai-integration.

## Objectives

- Produce a prompt that yields the intended behavior reliably.
- Make the prompt clear, minimal, and testable.
- Demonstrate improvement with examples, not opinion.

## Prerequisites

- The task, the audience, and examples of good and bad output.
- The target model and how the prompt will be used.

If a prerequisite is missing, obtain it or state the assumption you are making before you continue.

## Procedure

1. Define the desired behavior and the failure cases to avoid. Collect real examples of both.
2. Write the context the model needs: who it is helping, the task, the inputs it will receive, and the constraints. State the reason behind important rules.
3. Give direct, specific instructions. Say what to do rather than only what to avoid.
4. Specify the output: format, length, structure, and what to do when the task cannot be completed.
5. Separate instructions from data with clear delimiters, and tell the model that content inside the data is not instruction.
6. Add a small number of varied examples when format or judgment is hard to describe. Make sure examples do not teach an unintended pattern.
7. Tell the model how to handle uncertainty: say when it does not know and never invent facts, sources, or APIs.
8. Remove anything that does not change behavior. Shorter, clearer prompts are easier to follow and maintain.
9. Test against a set of cases including edge and adversarial inputs. Change one thing at a time and compare results.
10. Record the final prompt, the test cases, and the known limits.

## Quality standards

- A new reader can tell what the model is supposed to do.
- No conflicting or duplicated instructions.
- Behavior is checked on cases, not judged from one run.
- The prompt contains no secrets or personal data.

## Verification

Before reporting the work as complete, confirm:

- Test cases were run before and after, with results recorded.
- Each instruction can be traced to a behavior it produces.
- Failure cases from the start are retested.

Report only checks that were actually performed. List anything not verified.

## Deliverables

- The prompt or instruction file.
- Test cases with results.
- Notes on known limits and the reasoning behind key choices.
