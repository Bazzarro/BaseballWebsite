---
title: 'Version 2 Changelog'
description: 'A list of changes compiled since the Phase 1 version'
pubDate: 'Dec 1 2026'
heroImage: '../../assets/blog-placeholder-7.jpg'
---

## Intro
Before we begin, **thank you for believing in BAS** and our mission to deliver top-of-the-line software for the masses. We have listened to feedback from our investors and fans and are very happy with how the public has responded to our product. However, we are far from finished and have very ambitious plans for the future. We are excited to announce that we have **raised $5.5 million in capital** during our seed round. If you'd like to secure a part of the future of the sports industry, please contact us.

Our extensive feedback suggested that fans and users alike were generally interested in our product; however, there was a clear demand for more metrics from their game simulations. The biggest request was to merge our CLI with our dashboard for a complete package rather than a decoupled system. We agree with this consensus and have since delivered a large number of changes in our second version of BAS.

## Changes
Our biggest change since version 1.0 is merging the two tools we offer. We had a strong foundation and pivoted toward consolidating them into one cohesive package that aligns with our established goals as a company. Additionally, there is a new page, **Attendance Analytics**, that allows users to examine key metrics extracted from our extensive database—such as comparing runs and attendance by temperature. Now, more convenient than ever, anyone can launch our application locally and access the analytical data and metrics.

Here is the full list of changes implemented:

**Added:**
- New page on the dashboard for running the simulator
- New page on the dashboard for viewing visual data from database queries
- Increased our product's awesome meter by **143%**
- Included the team's venue size in the CLI attendance output

**Fixed:**
- 2020 season attendance data skew in the CLI
- Indoor stadium temperature data skew in the CLI
- Ticket ceiling $0 pricing issue in the CLI
- Removed old historical parks no longer in use from the CLI
- Font readability issue on the dashboard
- Matching baseball theme on the dashboard

**Note:**
Since most of our program averages all our data to compute expected values, we can set the rows we wish to ignore in the calculation to `NULL`. Additionally, as we continuously clean our data, some incomplete row values hurt our program's confidence in calculating results, and we are currently evaluating how to handle them.

## Future
For future plans, we're considering expanding to other sports such as football, soccer, and basketball. These sports share some of the same DNA that we have used to make our highly sophisticated predictions, and they can also benefit from our application when weighing expected attendance and establishing ticket prices. **Stay tuned for our next version update and more great news from BAS.**