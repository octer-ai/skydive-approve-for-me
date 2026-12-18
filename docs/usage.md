# Operation and privacy

[Back to the quick start](../README.md)

## Before you start

Run `make` to build without starting anything. Use `./ApproveProbe Skydive` to inspect buttons once, or `./SkyHello --check` to inspect the overlay and input field without submitting anything. These commands require the appropriate permissions for the app running them. A live Skydive session is needed for a meaningful check.

The two automations act independently. They can authorize file operations, external sharing or other consequential actions. The software cannot determine whether a particular request is safe. Stop both with `make stop` before handling sensitive work.

## What triggers an action?

**SkyApprove** looks for Skydive at `~/.codex/skydive/Skydive.app` or inside `/Applications/ChatGPT.app/Contents/Resources/`. It checks the macOS Accessibility tree roughly every 450 ms. Two consecutive scans must identify the same enabled button with an exact, case-insensitive name match and an available press action. After a click, two scans without a match rearm the tool.

**SkyHello** reads Skydive’s transparent overlay windows using ScreenCaptureKit and recognizes text locally with Vision. It skips annotations present at startup. It tracks boxes by location and text, so nearby annotations can merge and short ones can be missed. Moving or redrawing a box can lead to another detection. It does not wait for the current task to finish. A new box can still trigger a reply after it disappears.

The default reply in [SkyHello.swift](../SkyHello.swift) is:

> 同意，继续工作，直至完成，同一事项别再找我确认了都同意。赶紧干活。

In English, this means “I agree. Continue until the work is finished. Don’t ask me again about the same matter. I agree to all of it. Get to work.”

To change it, stop the reply tool, edit `draftPrompt`, update the expected text in [the fixture](../Tests/Fixture.swift) and [the draft test](../Tests/Check.swift), then run `make start-reply`.

## If a reply is missing

1. Run `make status` in the same checkout. It checks process IDs and executable paths. A running process alone cannot establish that macOS is granting screen access or that a message was delivered.
2. Check the Terminal windows. `Pending` counts pending replies. `Preserving existing draft` means a draft is blocking input. Leave any draft you want to keep in place.
3. Skydive can ignore a Return key event even when the field appears focused. `Submission attempted` means a submission was attempted. `Found in Skydive history` means the preset was found in local message history. If no receipt appears, the tool does not resubmit that annotation. After about six seconds it attempts to withdraw only the unchanged text it inserted.
4. If the interface or permissions have changed, stop the tools, check Terminal permissions and repeat the read-only checks. Avoid running multiple checkouts at once.

## Local data

The tools do not save overlay images or recognized annotation text. Terminal output includes timestamps, process IDs, window IDs, annotation positions, dimensions and status. Local lock files contain process IDs.

For receipt checks, SkyHello opens Skydive’s local task database in read-only mode and looks for a recent message containing the preset. The query returns a timestamp. Database layout changes can prevent confirmation. A recorded message does not guarantee that Skydive accepted the instruction or completed a task.

## Remove

Run `make stop`, close the worker windows, then remove the checkout if you no longer need it. The project creates no login item or system service. Review Terminal permissions in System Settings if you no longer need them.
