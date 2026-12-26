# Self-Learning Payment Reconciliation Agent

A human-in-the-loop workflow that matches incoming bank payments to pending invoices. SQL narrows the candidates, an LLM picks one, a human approves or corrects it on Telegram, and that decision is used as context next time.

Personal project built with dummy data.

![Workflow](screenshot.png)

## The problem

Bank narrations are short and unclear. `NEFT SHARMA TRD` for 45,000 could belong to *Sharma Traders* or *Sharma Textiles* when both have a pending invoice of the same amount. Amount matching alone cannot decide.

## How it works

```
Form -> Save bank entry -> Find candidates + past decisions
                                   |
                      candidates found?
                       no |          | yes
          Telegram alert             LLM suggests a match
                                     |
                              Telegram approval
                        approve |          | decline
                                |          Ask for correct invoice no.
                                +----+-----+
                                     |
                     Mark PAID, link entry, store decision
```

## Tech stack

- **n8n** for workflow orchestration
- **Google Gemini** (Flash) with structured JSON output
- **PostgreSQL** on Neon
- **Telegram Bot** for approvals

## Design decisions

- **SQL first, LLM second.** The model only sees invoices that already match on amount.
- **Human approval.** Nothing is marked as paid without a person confirming it.
- **Feedback memory.** The last 20 human decisions are passed to the LLM. This is not model training.
- **Safe updates.** A single statement updates the invoice, bank entry and memory together, and only if the invoice is still `PENDING`.

## Setup

1. Run `01_tables.sql` on any PostgreSQL database.
2. In n8n, import `workflow.json`.
3. Add your own credentials for Postgres, Gemini and Telegram.
4. Replace `YOUR_CHAT_ID` in the Telegram nodes.
5. Execute the workflow and submit the form.

## Demo

1. Submit `NEFT SHARMA TRD`, `45000`. The model suggests a client.
2. Decline it and reply with the other invoice number.
3. Reset invoice status: `UPDATE recon.invoices SET status = 'PENDING';`
4. Submit the same entry again. The suggestion now follows your correction.

## Limitations and next steps

- Matches only on exact amount (no partial payments or TDS).
- The confidence score is the model's own estimate, not a measured probability.
- The LLM's invoice ID is not yet validated against the candidate list in code.
- Accuracy has not yet been measured on a larger test set.
- Planned: retrieve similar past decisions with pgvector instead of the latest 20.
