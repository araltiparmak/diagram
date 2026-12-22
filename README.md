# diagram

An agent skill that draws architecture diagrams for technical docs. Every picture proves one claim.

> **An order can no longer be saved without its event.**

![Orders saves the order and its event in one database transaction. A new relay reads unsent events and publishes them to the order-events topic, which delivers them to Billing. Orders no longer publishes directly.](images/outbox.png)

Green is new, red is removed. [The source](skills/diagram/examples/outbox/outbox.d2) is 17 lines of text, and [the story around it](skills/diagram/examples/outbox/story.md) reads in a minute.

## Install

```bash
npx skills@latest add araltiparmak/diagram
brew install d2
```

It also needs Chrome, Edge or Chromium. Gantt charts and mind maps run Mermaid through `npx`. Tested on macOS with D2 0.10.1.

Then ask your agent:

```text
Draw what this pull request changes.
What happens when SNS is down? Show it.
Add an architecture picture to the README.
```

## Why it is different

- **A claim, not a topic.** "Order architecture" says nothing. The skill first writes a sentence that a reader could dispute, then draws the picture that proves it.
- **From the code.** For every arrow, the agent opens the line of code or config that makes it true. What it could not check, it calls an assumption.
- **Checked twice.** A script finds labels that are too small, cut off, overlapping or crossed by an arrow. Then the agent reads the picture as the reviewer who wants to block the change.
- **Text you can diff.** The source sits beside the document, and one command redraws it.

## More pictures

**When SNS is down, events wait.** One failure, played through to recovery. [Source](skills/diagram/examples/outbox/outage.d2)

<img src="images/outage.png" width="520" alt="The relay fails to publish while SNS is down, and the event stays unsent. The relay reads it again, publishes it, gets a confirmation and marks it as sent.">

**The invoice is made after the customer has an answer.** AWS icons, with one row for each stage. [Source](skills/diagram/examples/aws-icons.d2)

![A customer's request goes through CloudFront and API Gateway to the Orders function, which writes to the orders table and publishes to a queue. The Fulfilment function reads the queue and stores the invoice PDF in S3.](images/aws-icons.png)

## License

[MIT](LICENSE). The AWS icons are not in this repo: the skill downloads them on first use, and they belong to AWS.
