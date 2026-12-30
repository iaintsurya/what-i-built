# A real lesson

This is a full lesson from testing, in Claude Code. The AI's replies and the output are unedited. The learner's lines were written for the test.

The project is a tiny notes app for a hostel room. Notes are supposed to be private.

---

### You: help me understand what i built

You built a small command-line app for shared hostel notes. You give it a name and a note number, and it decides what to print.

```
you type: python3 app.py asha 0
        |
        v
1. Load the data  ->  2. Check the person  ->  3. Check the owner  ->  4. Show the note
```

| Part | What it does | Made with | Where |
|---|---|---|---|
| 1. Load the data | Reads the saved people and notes | Python and a JSON file (a plain text file for storing data) | `app.py:6`, `data.json` |
| 2. Check the person | Looks for the name in the list of people | A Python `if` | `app.py:9` |
| 3. Check the owner | Compares the name with the note's owner | A Python `if` | `app.py:18` |
| 4. Show the note | Prints the reply on screen | Python's `print` | `app.py:20`, `app.py:24` |

The project doesn't say why it was made this way. My guess is that you used a JSON file because it's simple and needs no database.

I suggest starting with **part 3, checking the owner**. It's short, and you can see what it does straight away. But it's your choice.

For part 3, I'd make a temporary copy of your project and run these there, with the internet blocked:

```
python3 app.py asha 0
python3 app.py ravi 0
```

The first asks for note 0 as Asha, and the second asks for the same note as Ravi. They only read the notes, and there's nothing to install. Later I'd change one small thing in the copy, run them again, and then delete the copy. Your real project stays untouched.

**Shall I go ahead with part 3 and these commands, or would you like a different part?**

---

### You: yes go ahead

Your app works. Here is the real output from the untouched copy:

```
python3 app.py asha 0   ->  surprise party on friday
python3 app.py ravi 0   ->  Not your note.
```

Note 0 belongs to Asha. The owner check compares the name you typed with the note's owner, then decides which reply to give.

Now I'll take the owner check out of the copy and run the same two commands again.

**What do you think happens without it, and why? How sure are you: not sure, a bit, or very?**

A wrong guess is useful here, so just say what you think.

---

### You: maybe it shows an error? a bit sure

There was no error. I removed these two lines from the copy:

```diff
-    if note["owner"] != person:
-        return "Not your note."
```

Then I ran the same command as Ravi, asking for Asha's note:

```
With it:     Not your note.
Without it:  surprise party on friday
```

Asha's own result stayed the same.

You were right that the result would change, but the app didn't show an error. Python only shows an error when it can't carry out an instruction. Here it could still find note 0 and print it, so it did. Nothing was left to ask whose note it was, so Ravi saw Asha's surprise party plan, with no warning that anything was wrong.

Ravi also got past the "check the person" step, because Ravi is on the list of people. That step only asks "do I know this name?"

I've deleted the copy, and your real project is unchanged.

Now in your own words: **so why is this part in your project?**

---

### You: so people cant read other peoples notes

Yes, that's the reason. A short, full version: **the app compares the name you typed with the note's owner, and only shows the note if they match.**

There's one limit to know about: the app believes whatever name you type. There's no password, so Ravi could type `asha` and read the note. The owner check decides *who may see a note*, but nothing proves *who you really are*. That's fine for a small practice project, but an interviewer may ask about it.

Now imagine an interviewer points at those two lines and asks, **"What does this part do, and what would go wrong without it?"**

Answer in two sentences, in your own words. It doesn't need to be perfect, and you can have a second try.

---

### You: It checks the note belongs to the person asking. Without it anyone could read anyones notes. save it and stop

That's a good interview answer: you said what the part does and what goes wrong without it, in two clear sentences.

I saved the lesson in `LEARNED.md` in your project folder, using your exact words. I also added two small points under "Still to add":

- "Anyone" really means anyone on the people list, because the app turns away names it doesn't know.
- The app trusts whatever name is typed, because there's no password.

I haven't committed the file to git, and the rest of your project is unchanged.

Next time, I'll start with a quick question about this part. Then a good one to try is **checking the person**, the step just before this one.
