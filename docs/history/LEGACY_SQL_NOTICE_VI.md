# Legacy SQL script archived — do not execute

`feedback_sentiment_svm.sql` previously contained `USE [Technomous_DB]` and was not suitable as a generic teammate installer. It has been moved out of `database/` to this history folder. Use `database/INSTALL_R3_FINAL.sql` for a fresh database. The old TEST migrations remain separately guarded by their own target database names and are not part of the clean-install sequence.
