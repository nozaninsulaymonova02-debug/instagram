import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/pages/settings/models/settings_option_model.dart';

/// Калидҳои танзимоти маҳаллӣ (дар телефон, барои ҳар корбар алоҳида).
class SettingsKeys {
  SettingsKeys._();

  static const String privateAccount = 'private_account';
  static const String closeFriends = 'close_friends';
  static const String blocked = 'blocked_users';
  static const String favorites = 'favorite_users';
  static const String muted = 'muted_users';
  static const String hiddenWords = 'hidden_words';
  static const String limits = 'limit_interactions';
}

/// Ҳамаи экранҳои on/off ва интихоб — матнҳо айнан мисли Instagram.
class SettingsConfig {
  SettingsConfig._();

  // ---------- Уведомления ----------
  static const ToggleConfig notifications = ToggleConfig(
    title: 'Уведомления',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: 'n_pause',
            title: 'Приостановить push-уведомления',
            subtitle: 'Временно приостановить уведомления',
          ),
          ToggleOption(
            key: 'n_messages_only',
            title: 'Только сообщения',
            subtitle: 'Получайте уведомления только о новых сообщениях и другие уведомления, связанные с сообщениями',
          ),
          ToggleOption(
            key: 'n_following_only',
            title: 'Только от профилей, на которые вы подписаны',
            subtitle: 'Получать уведомления о взаимодействиях только от профилей, на которые вы подписаны',
          ),
        ],
      ),
      ToggleSection(
        title: 'Ваш контент',
        options: [
          ToggleOption(
            key: 'n_likes',
            title: 'Отметки "Нравится" и реакции',
            icon: AppIcons.like,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_comments',
            title: 'Комментарии и ответы',
            icon: AppIcons.comment,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_stats',
            title: 'Значимые события и статистика',
            icon: Icons.bar_chart,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_remix',
            title: 'Ремиксы, повторное использование и сотрудничество',
            icon: Icons.loop,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_status',
            title: 'Статус контента',
            icon: Icons.timelapse,
            defaultValue: true,
          ),
        ],
      ),
      ToggleSection(
        title: 'Взаимодействия с вами',
        options: [
          ToggleOption(
            key: 'n_requests',
            title: 'Запросы на переписку и напоминания',
            icon: Icons.mark_email_unread_outlined,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_calls',
            title: 'Звонки',
            icon: AppIcons.phone,
          ),
          ToggleOption(
            key: 'n_mentions',
            title: 'Отметки и упоминания',
            icon: Icons.assignment_ind_outlined,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_geo',
            title: 'Передача геоданных',
            icon: Icons.location_on_outlined,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_followers',
            title: 'Подписчики и запросы на добавление в друзья',
            icon: AppIcons.addPerson,
            defaultValue: true,
          ),
        ],
      ),
      ToggleSection(
        title: 'Обновления для вас',
        options: [
          ToggleOption(
            key: 'n_content',
            title: 'Контент, который может вам понравиться',
            icon: AppIcons.reels,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_profiles',
            title: 'Профили, которые могут вам понравиться',
            icon: Icons.people_outline,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'n_features',
            title: 'Функции Instagram',
            icon: AppIcons.camera,
            defaultValue: true,
          ),
        ],
      ),
      ToggleSection(
        title: 'Другое',
        options: [
          ToggleOption(
            key: 'n_email',
            title: 'Электронные адреса',
            icon: Icons.mail_outline,
            defaultValue: true,
          ),
        ],
      ),
    ],
  );

  // ---------- Конфиденциальность профиля ----------
  static const ToggleConfig privacy = ToggleConfig(
    title: 'Конфиденциальность профиля',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: SettingsKeys.privateAccount,
            title: 'Закрытый профиль',
          ),
        ],
        footer:
            'Если у вас общедоступный профиль, ваши публикации видны всем пользователям в сети Instagram и вне ее, даже если у них нет профиля Instagram.\n\n'
            'Если у вас закрытый профиль, только одобренные вами подписчики будут видеть ваши публикации, а также список ваших подписчиков и подписок. '
            'Определенная информация в вашем профиле, например фото профиля и имя пользователя, видна всем в сети Instagram и вне ее.',
      ),
    ],
  );

  // ---------- История, прямой эфир и местоположение ----------
  static const ToggleConfig storyLive = ToggleConfig(
    title: 'История, прямой эфир и местоположение',
    sections: [
      ToggleSection(
        title: 'История',
        options: [
          ToggleOption(
            key: 's_replies',
            title: 'Разрешить ответы на истории',
            defaultValue: true,
          ),
          ToggleOption(
            key: 's_share',
            title: 'Разрешить делиться историей',
            subtitle: 'Подписчики смогут делиться вашей историей в сообщениях',
            defaultValue: true,
          ),
        ],
      ),
      ToggleSection(
        title: 'Прямой эфир',
        options: [ToggleOption(key: 's_live', title: 'Прямой эфир')],
      ),
      ToggleSection(
        title: 'Местоположение',
        options: [
          ToggleOption(
            key: 's_geo',
            title: 'Передача геоданных',
            subtitle: 'Карта в Instagram',
          ),
        ],
      ),
    ],
  );

  // ---------- Комментарии ----------
  static const ToggleConfig comments = ToggleConfig(
    title: 'Комментарии',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: 'c_allow',
            title: 'Разрешить комментарии',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'c_gif',
            title: 'Разрешить комментарии в формате GIF',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'c_filter',
            title: 'Скрыть оскорбительные комментарии',
            subtitle: 'Комментарии, которые могут быть оскорбительными, будут автоматически скрыты.',
            defaultValue: true,
          ),
        ],
      ),
    ],
  );

  // ---------- Ограничение взаимодействий ----------
  static const ToggleConfig limits = ToggleConfig(
    title: 'Ограничение взаимодействий',
    sections: [
      ToggleSection(
        title: 'Ограничьте взаимодействие с людьми, которые вас беспокоят',
        options: [
          ToggleOption(
            key: SettingsKeys.limits,
            title: 'Включить ограничения',
            subtitle: 'Временно ограничивайте возможность взаимодействия с вами с помощью сообщений, комментариев, меток и т. п.',
          ),
          ToggleOption(
            key: 'l_new_followers',
            title: 'Недавние подписчики',
            subtitle: 'Ограничить взаимодействия от недавних подписчиков',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'l_not_following',
            title: 'Профили, которые на вас не подписаны',
            defaultValue: true,
          ),
        ],
        footer:
            'Мы не сообщим другим пользователям, что вы включили эту функцию.',
      ),
    ],
  );

  // ---------- Число отметок «Нравится» ----------
  static const ToggleConfig likeCounts = ToggleConfig(
    title: 'Число отметок "Нравится" и репостов',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: 'lc_hide',
            title: 'Скрыть число отметок "Нравится" и репостов',
          ),
        ],
        footer:
            'Вы не будете видеть общее число отметок "Нравится" и репостов публикаций в ленте. '
            'Число отметок "Нравится" на ваших публикациях можно скрыть в настройках каждой публикации.',
      ),
    ],
  );

  // ---------- Архивирование и скачивание ----------
  static const ToggleConfig archiving = ToggleConfig(
    title: 'Архивирование и скачивание',
    sections: [
      ToggleSection(
        title: 'Сохранение в архив',
        options: [
          ToggleOption(
            key: 'a_story',
            title: 'Сохранить историю в архив',
            subtitle: 'Автоматически сохраняйте фото и видео в архиве, чтобы не занимать место на телефоне. Архив видите только вы.',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'a_live',
            title: 'Сохранять прямые эфиры в архив',
            subtitle: 'Сохраняйте прямые эфиры в архив автоматически. Только вы можете видеть свой архив.',
            defaultValue: true,
          ),
        ],
      ),
      ToggleSection(
        title: 'Сохранять в Фотопленку',
        options: [
          ToggleOption(
            key: 'a_original',
            title: 'Сохранять исходные фото',
            subtitle: 'Автоматически сохранять в Фотопленку неотредактированные фото и видео, снятые на камеру из ленты Instagram.',
          ),
          ToggleOption(
            key: 'a_story_gallery',
            title: 'Сохранять истории в галерею',
            subtitle: 'Автоматически сохранять ваши истории в галерею вашего телефона.',
          ),
        ],
      ),
    ],
  );

  // ---------- Использование данных ----------
  static const ToggleConfig dataUsage = ToggleConfig(
    title: 'Настройки сотового трафика',
    sections: [
      ToggleSection(
        title: 'Использовать меньше данных',
        options: [
          ToggleOption(
            key: 'd_saver',
            title: 'Режим экономии трафика',
            subtitle: 'Когда режим экономии включен, видео не загружаются заранее, чтобы сократить расход трафика.',
          ),
        ],
      ),
      ToggleSection(
        title: 'Качество загружаемых медиафайлов',
        options: [
          ToggleOption(
            key: 'd_hq',
            title: 'Загружать в самом высоком качестве',
            subtitle: 'Фото и видео всегда будут загружаться в самом высоком качестве, даже если загрузка занимает больше времени.',
          ),
        ],
      ),
    ],
  );

  // ---------- Экранҳои интихоб ----------
  static const ChoiceConfig friendsFeed = ChoiceConfig(
    key: 'friends_feed',
    title: 'Действия в ленте друзей',
    header: 'Кто может видеть ваши отметки "Нравится" и комментарии к видео Reels в ленте друзей',
    options: [
      ChoiceOption('mutual', 'Взаимные подписчики'),
      ChoiceOption('nobody', 'Никто'),
    ],
    defaultValue: 'mutual',
    footer: 'Выберите, кто сможет видеть ваши отметки "Нравится" и комментарии к видео Reels в ленте друзей.',
  );

  static const ChoiceConfig messages = ChoiceConfig(
    key: 'story_replies',
    title: 'Сообщения и ответы на истории',
    header: 'Кто может отвечать на ваши истории',
    options: [
      ChoiceOption('all', 'Все'),
      ChoiceOption('following', 'Люди, на которых вы подписаны'),
      ChoiceOption('off', 'Выкл.'),
    ],
    defaultValue: 'all',
  );

  static const ChoiceConfig mentions = ChoiceConfig(
    key: 'mentions',
    title: 'Метки и упоминания',
    header: 'Кто может отмечать вас и упоминать',
    options: [
      ChoiceOption('all', 'Все'),
      ChoiceOption('following', 'Люди, на которых вы подписаны'),
      ChoiceOption('nobody', 'Никто'),
    ],
    defaultValue: 'all',
  );

  static const ChoiceConfig timeLimit = ChoiceConfig(
    key: 'time_limit',
    title: 'Управление временем',
    header: 'Ежедневное ограничение',
    options: [
      ChoiceOption('off', 'Выкл.'),
      ChoiceOption('15', '15 минут'),
      ChoiceOption('30', '30 минут'),
      ChoiceOption('45', '45 минут'),
      ChoiceOption('60', '1 час'),
      ChoiceOption('120', '2 часа'),
    ],
    defaultValue: 'off',
    footer: 'Мы напомним вам закрыть Instagram, когда вы достигнете ежедневного лимита.',
  );
}

/// Экранҳои иловагӣ — ҳамон бандҳое, ки дар «Настройки и действия»-и Instagram ҳастанд.
class MoreSettingsConfig {
  MoreSettingsConfig._();

  static const String restricted = 'restricted_users';
  static const String hideStory = 'hide_story_users';

  static const ToggleConfig crossPosting = ToggleConfig(
    title: 'Перекрестная публикация',
    sections: [
      ToggleSection(
        title: 'Facebook',
        options: [
          ToggleOption(
            key: 'cp_posts',
            title: 'Делиться публикациями на Facebook',
            subtitle: 'Автоматически публиковать ваши публикации на Facebook',
          ),
          ToggleOption(
            key: 'cp_stories',
            title: 'Делиться историями на Facebook',
          ),
          ToggleOption(
            key: 'cp_reels',
            title: 'Делиться видео Reels на Facebook',
          ),
        ],
        footer: 'Выберите, какой контент будет автоматически публиковаться в связанных аккаунтах.',
      ),
    ],
  );

  static const ToggleConfig sharing = ToggleConfig(
    title: 'Настройки репостов и ремиксов',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: 'sh_story_posts',
            title: 'Публикации и видео Reels в историях',
            subtitle: 'Разрешить делиться вашими публикациями и видео Reels в историях',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'sh_messages',
            title: 'Репосты в сообщениях',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'sh_remix',
            title: 'Разрешить ремиксы',
            subtitle:
                'Другие смогут создавать ремиксы с вашими видео Reels и фото',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'sh_embed',
            title: 'Разрешить встраивание',
            subtitle: 'Ваши публикации и видео Reels можно будет встраивать на других сайтах',
            defaultValue: true,
          ),
        ],
      ),
    ],
  );

  static const ToggleConfig suggested = ToggleConfig(
    title: 'Рекомендуемый контент',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: 'sg_snooze',
            title: 'Приостановить рекомендации в ленте',
            subtitle: 'Рекомендуемые публикации не будут показываться в ленте 30 дней',
          ),
          ToggleOption(
            key: 'sg_sensitive',
            title: 'Меньше деликатного контента',
            defaultValue: true,
          ),
          ToggleOption(
            key: 'sg_political',
            title: 'Ограничить политический контент',
            defaultValue: true,
          ),
        ],
      ),
    ],
  );

  static const ToggleConfig permissions = ToggleConfig(
    title: 'Разрешения устройства',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: 'p_camera',
            title: 'Камера',
            icon: AppIcons.camera,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'p_photos',
            title: 'Фото и видео',
            icon: AppIcons.image,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'p_mic',
            title: 'Микрофон',
            icon: AppIcons.mic,
            defaultValue: true,
          ),
          ToggleOption(
            key: 'p_contacts',
            title: 'Контакты',
            icon: Icons.contacts_outlined,
          ),
          ToggleOption(
            key: 'p_location',
            title: 'Геоданные',
            icon: Icons.location_on_outlined,
          ),
        ],
        footer: 'Вы можете изменить эти разрешения в настройках устройства.',
      ),
    ],
  );

  static const ToggleConfig accessibility = ToggleConfig(
    title: 'Специальные возможности',
    sections: [
      ToggleSection(
        options: [
          ToggleOption(
            key: 'ac_captions',
            title: 'Субтитры',
            subtitle: 'Автоматически создаваемые субтитры для видео',
          ),
          ToggleOption(
            key: 'ac_alt',
            title: 'Альтернативный текст',
            subtitle: 'Описание фото для людей с нарушениями зрения',
            defaultValue: true,
          ),
          ToggleOption(key: 'ac_motion', title: 'Уменьшить движение'),
        ],
      ),
    ],
  );
}
