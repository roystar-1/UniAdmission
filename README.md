# UniAdmission

বাংলাদেশের পাবলিক বিশ্ববিদ্যালয়ের ভর্তি তথ্যের জন্য Flutter starter app.

## গুরুত্বপূর্ণ
- এই প্রজেক্টটি একটি প্রাথমিক starter; এতে থাকা বিশ্ববিদ্যালয়ের তালিকা সম্পূর্ণ নয়।
- কোনো আবেদন URL, যোগ্যতা বা সার্কুলার অনুমান করে যোগ করা হয়নি।
- প্রকাশের আগে প্রতিটি বিশ্ববিদ্যালয়ের তথ্য অফিসিয়াল ওয়েবসাইট/ভর্তি বিজ্ঞপ্তি থেকে যাচাই করতে হবে।
- অনলাইন JSON feed ব্যবহার করতে `UNIVERSITY_FEED_URL` build-time variable দিতে হবে। JSON হবে University object-এর array; fields: `name`, `shortName`, `location`, `website`, `portal`, `rules`.

## GitHub Actions দিয়ে APK
1. ZIP extract করে ভেতরের ফাইল ও `.github` ফোল্ডার repository-র root-এ upload করুন।
2. GitHub repository-তে Actions tab খুলুন।
3. `Build UniAdmission APK` workflow চালান।
4. সফল হলে workflow run-এর Artifacts অংশ থেকে `UniAdmission-release-apk` download করুন।
5. এটি test APK; production release-এর আগে signing, privacy policy, verified data এবং testing প্রয়োজন।

## Local build
`flutter pub get`
`flutter build apk --release`
