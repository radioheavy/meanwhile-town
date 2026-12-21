# meanwhile town

While Claude Code works, your town on [meanwhile.gripe](https://meanwhile.gripe) grows. Every edit is a brick, every passing test finishes a building on the spot, every failed test starts a small fire. No tests in your project? Buildings still go up, they just take twice the edits.

## Install

In your terminal, once per computer:

```sh
claude plugin marketplace add radioheavy/meanwhile-town
claude plugin install meanwhile-town@meanwhile-town
```

Type `/town` in Claude Code any time to open your town. To start, found a town on [meanwhile.gripe/town.html](https://meanwhile.gripe/town.html). The page gives you one line that saves your town key to `~/.config/meanwhile/town`. Start a new Claude Code session and keep working.

## What you'll see

Now and then one line in Claude Code: a building finished, a monument raised, a new age, or the map passing 10, 100, 1000 towns. Claude never waits for the town; the signal goes out in the background.

## What it sends

One word per step, to `https://meanwhile.gripe/api/signal`: `edit`, `pass`, `error` or `cmd`. Never code, file names, commands or output. The test-or-not decision is made on your machine by [`scripts/sinyal.sh`](scripts/sinyal.sh), which is short enough to read before installing.

The server keeps your town's name, age, buildings and counts. No IP addresses, accounts or email.

## Leave

`claude plugin uninstall meanwhile-town` and delete `~/.config/meanwhile/town`.

## License

MIT
