# diagram

An agent skill that draws what a change changes, and what happens when it fails. Every picture proves one claim.

![With private_bucket = true, visitors reach CloudFront over HTTPS and CloudFront reads the site bucket with signed requests, which is new. The S3 website endpoint is removed, and with it the plain HTTP reads from CloudFront and from anyone who went there directly.](images/private-bucket.png)

Green is new, red is removed. The change is [a real pull request](https://github.com/araltiparmak/terraform-modules/pull/5), [the source](images/private-bucket.d2) is 14 lines of text, and every arrow stands on a line of code:

- **HTTPS:** CloudFront [redirects HTTP to HTTPS](https://github.com/araltiparmak/terraform-modules/blob/9343642c3a908494afa6e2e8e302938ba464eae6/static-site/cloudfront.tf#L41).
- **signed GET (OAC):** CloudFront [signs every request](https://github.com/araltiparmak/terraform-modules/blob/9343642c3a908494afa6e2e8e302938ba464eae6/static-site/cloudfront.tf#L5-L12), and the bucket policy [accepts only this distribution](https://github.com/araltiparmak/terraform-modules/blob/9343642c3a908494afa6e2e8e302938ba464eae6/static-site/iam.tf#L18-L37).
- **HTTP GET, removed:** the private bucket has no [website endpoint](https://github.com/araltiparmak/terraform-modules/blob/9343642c3a908494afa6e2e8e302938ba464eae6/static-site/s3.tf#L24-L36), so CloudFront no longer [reads it over HTTP](https://github.com/araltiparmak/terraform-modules/blob/9343642c3a908494afa6e2e8e302938ba464eae6/static-site/cloudfront.tf#L22-L31).
- **public read, removed:** the policy that [let anyone read](https://github.com/araltiparmak/terraform-modules/blob/9343642c3a908494afa6e2e8e302938ba464eae6/static-site/iam.tf#L1-L16) is gone, and [public access is blocked](https://github.com/araltiparmak/terraform-modules/blob/9343642c3a908494afa6e2e8e302938ba464eae6/static-site/s3.tf#L6-L13).

## The same prompt without the skill

> Draw a picture for the pull request that shows what commit 9343642 changes in static-site/ when private_bucket is true.

![Two panels, before and after, each with a visitor, CloudFront and an S3 bucket that lists its endpoint, its public access block and its policy. Two lines of notes stand below.](images/without-skill.png)

It is correct too, but it has 128 words instead of 43, and the reader has to compare two panels to find the change. Both pictures are the second of three runs with the same model, as they came out.

## Install

```bash
npx skills@latest add araltiparmak/diagram
brew install d2
```

It also needs Chrome, Edge or Chromium. Tested on macOS with D2 0.10.1 and 0.12.0.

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

**When SNS is down, events wait.** One failure, played through to recovery. [Source](skills/diagram/examples/outbox/outage.d2), and [the story around it](skills/diagram/examples/outbox/story.md)

<img src="images/outage.png" width="520" alt="The relay fails to publish while SNS is down, and the event stays unsent. The relay reads it again, publishes it, gets a confirmation and marks it as sent.">

**The invoice is made after the customer has an answer.** AWS icons, with one row for each stage. [Source](skills/diagram/examples/aws-icons.d2)

![A customer's request goes through CloudFront and API Gateway to the Orders function, which writes to the orders table and publishes to a queue. The Fulfilment function reads the queue and stores the invoice PDF in S3.](images/aws-icons.png)

## License

[MIT](LICENSE). The AWS icons are not in this repo: the skill downloads them on first use, and they belong to AWS.
