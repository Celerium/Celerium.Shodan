---
title: Contributing
parent: Home
nav_order: 3
---

[Source Contributing Guide](https://github.com/Celerium/Celerium.Shodan/blob/main/.github/CONTRIBUTING.md)

---

# How to contribute to this module

> Please note: As a loose rule any pull requests for general code cleanup will generally be merged when a new version is released. I have a limited number of hours per week to review and test pull requests. I will do my best to test pull requests within a reasonable time frame, but no guarantees can be made

## **Did you find a bug?**

* **Ensure the bug was not already reported** by searching on GitHub under [Issues](https://github.com/Celerium/Celerium.Shodan/issues)

* If you're unable to find an open issue addressing the problem, [open a new one](https://github.com/Celerium/Celerium.Shodan/issues/new/choose)
  * Be sure to include a **title and clear description**, as much relevant information as possible, and a **code sample** or an **executable test case** demonstrating the expected behavior that is not occurring

## **Did you write a patch that fixes a bug?**

* [ ] Submit a pull request to the **main** branch
* [ ] Ensure the pull request description clearly describes the problem and solution

If the feature is accepted and I have time to test, the pull request will be approved

## **Do you intend to add a new feature or change an existing one?**

* Suggest your change by creating a GitHub issue tagged with "Enhancement"

* Create a branch and start working on your new feature, following feedback from the community

* Once the new feature is ready,

  * [ ] Update any documentation if needed
  * [ ] Submit a pulling request to the **main** branch

If the feature is accepted and I have time to test, the pull request will be approved

Thanks! :heart:

---

## **Before you submit**

* **Never include a Shodan API key** in an issue, pull request, log, or test. The API key is sent as the `key` query parameter of REST API requests, so do not paste an unredacted request URL. Use `your-api-key` as a placeholder
* Run the tests with `./build/Invoke-PesterTests.ps1 -Version <version> -BuildTarget notBuilt`. The tests never need a live API call or an API key
* New or changed endpoints must be added to the [Tracking CSV](TrackingCSV)
* Functions that are not read-only (`New-`, `Set-`, `Add-`, `Remove-`, `Enable-`, `Disable-`) must support `-WhatIf` & use a `ConfirmImpact` of `High`

---

> Based off of the Ruby on Rails project [contribution guide](https://github.com/rails/rails/blob/master/CONTRIBUTING.md)
