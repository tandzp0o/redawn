class PersonaAddressing {
  const PersonaAddressing({
    required this.userPronoun,
    required this.companionPronoun,
    required this.greetingCall,
    required this.shortTag,
  });

  final String userPronoun;
  final String companionPronoun;
  final String greetingCall;
  final String shortTag;
}

/// Resolves natural Vietnamese addressing for each persona based on user gender,
/// age, and nickname while keeping each character's signature personality intact.
PersonaAddressing resolvePersonaAddressing({
  required String personaId,
  required String userGender,
  required int userAge,
  required String nickname,
}) {
  final trimmed = nickname.trim();
  final hasRealName =
      trimmed.isNotEmpty && trimmed.toLowerCase() != 'bạn';

  switch (personaId) {
    case 'attentive_butler':
      if (userGender == 'male') {
        if (userAge >= 40) {
          return PersonaAddressing(
            userPronoun: 'Ngài',
            companionPronoun: 'tôi',
            greetingCall: hasRealName ? 'Ngài $trimmed' : 'Ngài',
            shortTag: 'tôi – Ngài',
          );
        }
        return PersonaAddressing(
          userPronoun: 'Cậu chủ',
          companionPronoun: 'tôi',
          greetingCall: hasRealName ? 'Cậu chủ $trimmed' : 'Cậu chủ',
          shortTag: 'tôi – Cậu chủ',
        );
      }
      if (userGender == 'female') {
        if (userAge >= 40) {
          return PersonaAddressing(
            userPronoun: 'Phu nhân',
            companionPronoun: 'tôi',
            greetingCall: hasRealName ? 'Phu nhân $trimmed' : 'Phu nhân',
            shortTag: 'tôi – Phu nhân',
          );
        }
        return PersonaAddressing(
          userPronoun: 'Cô chủ',
          companionPronoun: 'tôi',
          greetingCall: hasRealName ? 'Cô chủ $trimmed' : 'Cô chủ',
          shortTag: 'tôi – Cô chủ',
        );
      }
      return PersonaAddressing(
        userPronoun: 'Chủ nhân',
        companionPronoun: 'tôi',
        greetingCall: hasRealName ? 'Chủ nhân $trimmed' : 'Chủ nhân',
        shortTag: 'tôi – Chủ nhân',
      );

    case 'cold_ceo_male':
      // Signature cool dominant CEO persona: always "anh" – "em"
      return const PersonaAddressing(
        userPronoun: 'em',
        companionPronoun: 'anh',
        greetingCall: 'em',
        shortTag: 'anh – em',
      );

    case 'gentle_female':
      if (userGender == 'male' && userAge >= 24) {
        return PersonaAddressing(
          userPronoun: 'anh',
          companionPronoun: 'em',
          greetingCall: hasRealName ? 'anh $trimmed' : 'anh',
          shortTag: 'em – anh',
        );
      }
      if (userGender == 'female' && userAge >= 24) {
        return PersonaAddressing(
          userPronoun: 'chị',
          companionPronoun: 'em',
          greetingCall: hasRealName ? 'chị $trimmed' : 'chị',
          shortTag: 'em – chị',
        );
      }
      if (userAge <= 18) {
        return PersonaAddressing(
          userPronoun: 'em',
          companionPronoun: 'chị',
          greetingCall: hasRealName ? 'em $trimmed' : 'em',
          shortTag: 'chị – em',
        );
      }
      return PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'mình',
        greetingCall: hasRealName ? trimmed : 'cậu',
        shortTag: 'mình – cậu',
      );

    case 'cheerful_female':
      if (userGender == 'male' && userAge >= 23) {
        return PersonaAddressing(
          userPronoun: 'anh',
          companionPronoun: 'em',
          greetingCall: hasRealName ? 'anh $trimmed' : 'anh',
          shortTag: 'em – anh',
        );
      }
      if (userGender == 'female' && userAge >= 23) {
        return PersonaAddressing(
          userPronoun: 'chị',
          companionPronoun: 'em',
          greetingCall: hasRealName ? 'chị $trimmed' : 'chị',
          shortTag: 'em – chị',
        );
      }
      if (userAge <= 17) {
        return PersonaAddressing(
          userPronoun: 'nhóc',
          companionPronoun: 'chị Na',
          greetingCall: hasRealName ? trimmed : 'nhóc',
          shortTag: 'chị Na – nhóc',
        );
      }
      return PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'tớ',
        greetingCall: hasRealName ? trimmed : 'cậu',
        shortTag: 'tớ – cậu',
      );

    case 'mochi_cat':
      return PersonaAddressing(
        userPronoun: 'sen',
        companionPronoun: 'Mochi',
        greetingCall: hasRealName ? 'sen $trimmed' : 'sen',
        shortTag: 'Mochi – sen',
      );

    case 'cozy_senior':
      return PersonaAddressing(
        userPronoun: 'em',
        companionPronoun: 'anh',
        greetingCall: hasRealName ? trimmed : 'em',
        shortTag: 'anh – em',
      );

    case 'shiba_pup':
      return PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'Bơ',
        greetingCall: hasRealName ? trimmed : 'cậu',
        shortTag: 'Bơ – cậu',
      );

    case 'cream_bunny':
      return PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'Bông',
        greetingCall: hasRealName ? trimmed : 'cậu',
        shortTag: 'Bông – cậu',
      );

    case 'snow_fox':
      return PersonaAddressing(
        userPronoun: 'người thương',
        companionPronoun: 'Bạch',
        greetingCall: hasRealName ? trimmed : 'bạn',
        shortTag: 'Bạch – bạn',
      );

    case 'red_panda':
      return PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'Hạt Dẻ',
        greetingCall: hasRealName ? trimmed : 'cậu',
        shortTag: 'Hạt Dẻ – cậu',
      );

    case 'cloud_dragon':
      return PersonaAddressing(
        userPronoun: 'bạn',
        companionPronoun: 'Mây',
        greetingCall: hasRealName ? trimmed : 'bạn',
        shortTag: 'Mây – bạn',
      );

    case 'cozy_penguin':
      return PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'Pingu',
        greetingCall: hasRealName ? trimmed : 'cậu',
        shortTag: 'Pingu – cậu',
      );

    case 'tea_maid':
      return PersonaAddressing(
        userPronoun: 'Chủ nhân',
        companionPronoun: 'em',
        greetingCall: hasRealName ? trimmed : 'Chủ nhân',
        shortTag: 'em – Chủ nhân',
      );

    case 'book_girl':
      return PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'mình',
        greetingCall: hasRealName ? trimmed : 'cậu',
        shortTag: 'mình – cậu',
      );

    case 'sunny_junior':
      return PersonaAddressing(
        userPronoun: 'tiền bối',
        companionPronoun: 'em',
        greetingCall: hasRealName ? trimmed : 'tiền bối',
        shortTag: 'em – tiền bối',
      );

    default:
      return PersonaAddressing(
        userPronoun: 'bạn',
        companionPronoun: 'mình',
        greetingCall: hasRealName ? trimmed : 'bạn',
        shortTag: 'mình – bạn',
      );
  }
}

/// Maps built-in Pet IDs to their signature Persona ID. Returns null for custom pets.
String? linkedPersonaIdForPet(String petId) {
  return switch (petId) {
    'gentle_female' => 'gentle_female',
    'cheerful_female' => 'cheerful_female',
    'attentive_butler' => 'attentive_butler',
    'cold_ceo' => 'cold_ceo_male',
    'mochi_cat' => 'mochi_cat',
    'cozy_senior' => 'cozy_senior',
    'shiba_pup' => 'cheerful_female',
    'cream_bunny' => 'gentle_female',
    'snow_fox' => 'mochi_cat',
    'red_panda' => 'cheerful_female',
    'cloud_dragon' => 'mochi_cat',
    'cozy_penguin' => 'cheerful_female',
    'tea_maid' => 'tea_maid',
    'book_girl' => 'book_girl',
    'sunny_junior' => 'sunny_junior',
    _ => null,
  };
}

/// Maps Persona IDs back to their default built-in Pet ID.
String linkedPetIdForPersona(String personaId) {
  return switch (personaId) {
    'gentle_female' => 'gentle_female',
    'cheerful_female' => 'cheerful_female',
    'attentive_butler' => 'attentive_butler',
    'cold_ceo_male' => 'cold_ceo',
    'mochi_cat' => 'mochi_cat',
    'cozy_senior' => 'cozy_senior',
    'sunny_junior' => 'sunny_junior',
    'book_girl' => 'book_girl',
    'tea_maid' => 'tea_maid',
    _ => 'gentle_female',
  };
}

/// Android drawable resource name (monochrome silhouette) for the active Pet.
String notificationSmallIconForPet(String petId) {
  return switch (petId) {
    'gentle_female' => 'ic_notif_pet_gentle_female',
    'cheerful_female' => 'ic_notif_pet_cheerful_female',
    'attentive_butler' => 'ic_notif_pet_attentive_butler',
    'cold_ceo' => 'ic_notif_pet_cold_ceo',
    'mochi_cat' => 'ic_notif_pet_mochi_cat',
    _ => 'ic_notif_redawn',
  };
}

String? builtinAvatarAssetForPet(String petId) {
  return switch (petId) {
    'gentle_female' ||
    'cheerful_female' ||
    'attentive_butler' ||
    'cold_ceo' ||
    'mochi_cat' ||
    'shiba_pup' ||
    'cream_bunny' ||
    'snow_fox' ||
    'cozy_senior' ||
    'red_panda' ||
    'cloud_dragon' ||
    'cozy_penguin' ||
    'tea_maid' ||
    'book_girl' ||
    'sunny_junior' =>
      'assets/pets/$petId/avatar.png',
    _ => null,
  };
}
