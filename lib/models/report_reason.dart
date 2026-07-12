enum ReportReason {
  nudityOrSexualContent,
  bullyingOrHarassment,
  hateSpeech,
  violenceOrThreats,
  selfHarm,
  spamOrScam,
  copyright,
  other,
}

extension ReportReasonLabel on ReportReason {
  String get label {
    switch (this) {
      case ReportReason.nudityOrSexualContent:
        return 'Nudity or sexual content';
      case ReportReason.bullyingOrHarassment:
        return 'Bullying or harassment';
      case ReportReason.hateSpeech:
        return 'Hate speech';
      case ReportReason.violenceOrThreats:
        return 'Violence or threats';
      case ReportReason.selfHarm:
        return 'Self-harm content';
      case ReportReason.spamOrScam:
        return 'Spam or scam';
      case ReportReason.copyright:
        return 'Copyright infringement';
      case ReportReason.other:
        return 'Something else';
    }
  }

  String get description {
    switch (this) {
      case ReportReason.nudityOrSexualContent:
        return 'Explicit nudity, sexual activity, or sexual exploitation.';
      case ReportReason.bullyingOrHarassment:
        return 'Targeted abuse, intimidation, or unwanted harassment.';
      case ReportReason.hateSpeech:
        return 'Attacks or hateful content aimed at a protected group.';
      case ReportReason.violenceOrThreats:
        return 'Graphic violence, credible threats, or encouragement of harm.';
      case ReportReason.selfHarm:
        return 'Content encouraging or graphically depicting self-harm.';
      case ReportReason.spamOrScam:
        return 'Misleading promotions, repeated spam, or attempted fraud.';
      case ReportReason.copyright:
        return 'Content that appears to use someone else’s work without permission.';
      case ReportReason.other:
        return 'A different safety or policy concern.';
    }
  }
}
