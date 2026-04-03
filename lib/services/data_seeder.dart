import 'package:flutter/foundation.dart';
import 'package:the_game_award/models/user.dart';
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/services/user_service.dart';
import 'package:the_game_award/services/genre_service.dart';
import 'package:the_game_award/services/game_service.dart';
import 'package:the_game_award/services/category_service.dart';

class DataSeeder {
  final UserService _userService = UserService();
  final GenreService _genreService = GenreService();
  final GameService _gameService = GameService();
  final CategoryService _categoryService = CategoryService();

  Future<void> seedDatabase() async {
    try {
      final users = await _userService.getAllUsers();
      final now = DateTime.now();
      if (users.isNotEmpty) {
        // Database already seeded — ensure category expiration dates are up-to-date
        await _ensureCategoryDatesUpdated(now.year);
        debugPrint('Database already seeded; category dates updated');
        return;
      }

      await _genreService.initializeDefaultGenres();

      final adminResult = await _userService.register(
        User(
          name: 'Admin',
          email: 'admin@uff.com',
          password: '123456',
          role: 0,
        ),
      );

      final user1Result = await _userService.register(
        User(
          name: 'Pedro',
          email: 'pedro@uff.com',
          password: '123456',
          role: 1,
        ),
      );

      final user2Result = await _userService.register(
        User(name: 'João', email: 'joao@uff.com', password: '123456', role: 1),
      );

      final user3Result = await _userService.register(
        User(
          name: 'Danilo',
          email: 'danilo@uff.com',
          password: '123456',
          role: 1,
        ),
      );

      final user4Result = await _userService.register(
        User(
          name: 'Miguel',
          email: 'miguel@uff.com',
          password: '123456',
          role: 1,
        ),
      );

      if (adminResult['success'] != true) {
        debugPrint('Failed to create admin user');
        return;
      }

      final admin = adminResult['user'] as User;

      final genres = await _genreService.getAllGenres();
      final actionGenre = genres.firstWhere((g) => g.name == 'Action');
      final rpgGenre = genres.firstWhere((g) => g.name == 'RPG');
      final adventureGenre = genres.firstWhere((g) => g.name == 'Adventure');
      final indieGenre = genres.firstWhere((g) => g.name == 'Indie');
      final platformGenre = genres.firstWhere((g) => g.name == 'Platform');
      final metroidvaniaGenre = genres.firstWhere(
        (g) => g.name == 'Metroidvania',
      );
      final rogueLikeGenre = genres.firstWhere((g) => g.name == 'Rogue-like');
      final survivalHorrorGenre = genres.firstWhere(
        (g) => g.name == 'Survival Horror',
      );
      final openWorldGenre = genres.firstWhere((g) => g.name == 'Open World');
      final fightingGenre = genres.firstWhere((g) => g.name == 'Fighting');
      final racingGenre = genres.firstWhere((g) => g.name == 'Racing');

      final games = [
        Game(
          userId: admin.id!,
          name: '2XKO',
          description: 'A new fighting game experience from Riot Games',
          releaseDate: '2025-05-14',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/2xko.jpg',
          genreIds: [actionGenre.id!, fightingGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Absolum',
          description: 'An innovative indie experience',
          releaseDate: '2025-03-20',
          imageUrl: 'https://cdn.thegameawards.com/1/2025/11/absoolum.jpg',
          genreIds: [indieGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Avowed',
          description: 'A first-person RPG set in the world of Eora',
          releaseDate: '2025-02-18',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/avowed.jpg',
          genreIds: [rpgGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Ball x Pit',
          description: 'A unique indie puzzle adventure',
          releaseDate: '2025-04-10',
          imageUrl: 'https://cdn.thegameawards.com/1/2025/11/ballxpit.jpg',
          genreIds: [indieGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Blue Prince',
          description: 'A charming indie adventure',
          releaseDate: '2025-06-05',
          imageUrl: 'https://cdn.thegameawards.com/1/2025/11/blue_prince-1.jpg',
          genreIds: [indieGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Capcom Fighting Collection 2',
          description: 'Classic Capcom fighting games remastered',
          releaseDate: '2025-03-15',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/capcom_fighting.jpg',
          genreIds: [actionGenre.id!, fightingGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Clair Obscur: Expedition 33',
          description:
              'Once a year, the Paintress wakes and paints upon her monolith. Destroy the Paintress, so she can never paint death again.',
          releaseDate: '2025-04-24',
          imageUrl:
              'https://cdn.thegameawards.com/1/2025/11/expedition33-1.jpg',
          genreIds: [rpgGenre.id!, indieGenre.id!, adventureGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Death Stranding 2: On the Beach',
          description:
              'Sam inicia uma nova jornada para salvar a humanidade da extinção neste mundo repleto de inimigos sobrenaturais.',
          releaseDate: '2025-06-26',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/death_stranding_2-1.jpg',
          genreIds: [actionGenre.id!, adventureGenre.id!, openWorldGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Donkey Kong Bananza',
          description:
              'Donkey Kong se aventura no subsolo com Pauline para recuperar os Cristais de Banândio.',
          releaseDate: '2025-07-17',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/donkey_kong_banaza-1.jpg',
          genreIds: [platformGenre.id!, adventureGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Fatal Fury: City of the Wolves',
          description: 'The legendary fighting series returns',
          releaseDate: '2025-04-26',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/fatal_fury.jpg',
          genreIds: [actionGenre.id!, fightingGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Ghost of Yōtei',
          description: 'A new samurai adventure in feudal Japan',
          releaseDate: '2025-08-20',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/ghost_yotei-2.jpg',
          genreIds: [actionGenre.id!, adventureGenre.id!, openWorldGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Hades II',
          description:
              'The first-ever sequel from Supergiant Games, an action-packed rogue-like rooted in Greek myth and witchcraft.',
          releaseDate: '2025-09-25',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/hades_2.jpg',
          genreIds: [rogueLikeGenre.id!, actionGenre.id!, indieGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Hollow Knight: Silksong',
          description:
              'As Hornet, adventure through a kingdom ruled by silk and song in this epic sequel to Hollow Knight.',
          releaseDate: '2025-09-04',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/hollow_knight_silksong-2.jpg',
          genreIds: [metroidvaniaGenre.id!, platformGenre.id!, indieGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Kingdom Come: Deliverance II',
          description:
              'Um RPG de ação medieval realista que continua a história de Henry.',
          releaseDate: '2025-02-04',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/kcd2.jpg',
          genreIds: [rpgGenre.id!, openWorldGenre.id!, adventureGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'LEGO Party!',
          description: 'A fun party game experience in the LEGO universe',
          releaseDate: '2025-05-22',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/lego_party.jpg',
          genreIds: [actionGenre.id!, adventureGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'LEGO Voyagers',
          description: 'Embark on an adventure across the LEGO multiverse',
          releaseDate: '2025-06-12',
          imageUrl: 'https://cdn.thegameawards.com/1/2024/11/lego_voyagers.jpg',
          genreIds: [adventureGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Mario Kart World',
          description: 'The ultimate Mario Kart racing experience',
          releaseDate: '2025-07-30',
          imageUrl:
              'https://cdn.thegameawards.com/1/2025/11/mario_kart_world.jpg',
          genreIds: [racingGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Monster Hunter Wilds',
          description:
              'Hunt massive monsters in breathtaking open world environments',
          releaseDate: '2025-02-28',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/monster_hunter_wilds-1.jpg',
          genreIds: [rpgGenre.id!, actionGenre.id!, openWorldGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Mortal Kombat: Legacy Kollection',
          description: 'Classic Mortal Kombat games in one collection',
          releaseDate: '2025-04-08',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/mortal_kombat_legacy.jpg',
          genreIds: [actionGenre.id!, fightingGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Silent Hill f',
          description: 'A new terrifying chapter in the Silent Hill saga',
          releaseDate: '2025-10-15',
          imageUrl: 'https://cdn.thegameawards.com/1/2025/11/silent_hill_f.jpg',
          genreIds: [survivalHorrorGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Sonic Racing: CrossWorlds',
          description: 'Sonic and friends race across dimensions',
          releaseDate: '2025-08-14',
          imageUrl:
              'https://cdn.thegameawards.com/1/2025/11/sonic_racing_crossworlds.jpg',
          genreIds: [racingGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Split Fiction',
          description: 'A co-op adventure from the creators of It Takes Two',
          releaseDate: '2025-03-07',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/split_fiction-2.jpg',
          genreIds: [actionGenre.id!, adventureGenre.id!, platformGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'The Outer Worlds 2',
          description: 'Continue your space adventure in this RPG sequel',
          releaseDate: '2025-11-20',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/outer_worlds_2.jpg',
          genreIds: [rpgGenre.id!, openWorldGenre.id!],
        ),
        Game(
          userId: admin.id!,
          name: 'Virtua Fighter 5 R.E.V.O. World Stage',
          description: 'The classic 3D fighting game returns',
          releaseDate: '2025-05-30',
          imageUrl:
              'https://cdn.thegameawards.com/1/2024/11/virtua_fighter_5.jpg',
          genreIds: [actionGenre.id!, fightingGenre.id!],
        ),
      ];

      final createdGames = <Game>[];
      for (final game in games) {
        final created = await _gameService.createGame(game);
        if (created != null) {
          createdGames.add(created);
        }
      }

      final categories = [
        model.Category(
          userId: admin.id!,
          title: 'Game of the Year',
          description:
              'Recognizing a game that delivers the absolute best experience across all creative and technical fields.',
          date: DateTime(now.year, 12, 31).toIso8601String(),
        ),
        model.Category(
          userId: admin.id!,
          title: 'Best Narrative',
          description:
              'For outstanding storytelling and narrative development in a game.',
          date: DateTime(now.year, 12, 31).toIso8601String(),
        ),
        model.Category(
          userId: admin.id!,
          title: 'Best RPG',
          description:
              'For the best game designed with rich player character customization and progression, including massively multiplayer experiences.',
          date: DateTime(now.year, 12, 31).toIso8601String(),
        ),
        model.Category(
          userId: admin.id!,
          title: 'Best Family Game',
          description:
              'For the best game appropriate for family play, irrespective of genre or platform.',
          date: DateTime(now.year, 12, 31).toIso8601String(),
        ),
        model.Category(
          userId: admin.id!,
          title: 'Best Independent Game',
          description:
              'For outstanding creative and technical achievement in a game made outside the traditional publisher system.',
          date: DateTime(now.year, 12, 31).toIso8601String(),
        ),
        model.Category(
          userId: admin.id!,
          title: 'Best Fighting Game',
          description:
              'For the best game designed primarily around head-to-head combat.',
          date: DateTime(now.year, 12, 31).toIso8601String(),
        ),
      ];

      final createdCategories = <model.Category>[];
      for (final category in categories) {
        final created = await _categoryService.createCategory(category);
        if (created != null) {
          createdCategories.add(created);
        }
      }

      if (createdGames.isNotEmpty && createdCategories.isNotEmpty) {
        // Game of the Year (index 0)
        await _categoryService.addGameToCategory(
          createdCategories[0].id!,
          createdGames[6].id!,
        ); // Clair Obscur
        await _categoryService.addGameToCategory(
          createdCategories[0].id!,
          createdGames[7].id!,
        ); // Death Stranding 2
        await _categoryService.addGameToCategory(
          createdCategories[0].id!,
          createdGames[8].id!,
        ); // Donkey Kong Bananza
        await _categoryService.addGameToCategory(
          createdCategories[0].id!,
          createdGames[11].id!,
        ); // Hades II
        await _categoryService.addGameToCategory(
          createdCategories[0].id!,
          createdGames[12].id!,
        ); // Hollow Knight: Silksong
        await _categoryService.addGameToCategory(
          createdCategories[0].id!,
          createdGames[13].id!,
        ); // Kingdom Come: Deliverance II

        // Best Narrative (index 1)
        await _categoryService.addGameToCategory(
          createdCategories[1].id!,
          createdGames[6].id!,
        ); // Clair Obscur
        await _categoryService.addGameToCategory(
          createdCategories[1].id!,
          createdGames[7].id!,
        ); // Death Stranding 2
        await _categoryService.addGameToCategory(
          createdCategories[1].id!,
          createdGames[10].id!,
        ); // Ghost of Yōtei
        await _categoryService.addGameToCategory(
          createdCategories[1].id!,
          createdGames[13].id!,
        ); // Kingdom Come: Deliverance II
        await _categoryService.addGameToCategory(
          createdCategories[1].id!,
          createdGames[19].id!,
        ); // Silent Hill f

        // Best RPG (index 2)
        await _categoryService.addGameToCategory(
          createdCategories[2].id!,
          createdGames[2].id!,
        ); // Avowed
        await _categoryService.addGameToCategory(
          createdCategories[2].id!,
          createdGames[6].id!,
        ); // Clair Obscur
        await _categoryService.addGameToCategory(
          createdCategories[2].id!,
          createdGames[13].id!,
        ); // Kingdom Come: Deliverance II
        await _categoryService.addGameToCategory(
          createdCategories[2].id!,
          createdGames[17].id!,
        ); // Monster Hunter Wilds
        await _categoryService.addGameToCategory(
          createdCategories[2].id!,
          createdGames[22].id!,
        ); // The Outer Worlds 2

        // Best Family Game (index 3)
        await _categoryService.addGameToCategory(
          createdCategories[3].id!,
          createdGames[8].id!,
        ); // Donkey Kong Bananza
        await _categoryService.addGameToCategory(
          createdCategories[3].id!,
          createdGames[14].id!,
        ); // LEGO Party!
        await _categoryService.addGameToCategory(
          createdCategories[3].id!,
          createdGames[15].id!,
        ); // LEGO Voyagers
        await _categoryService.addGameToCategory(
          createdCategories[3].id!,
          createdGames[16].id!,
        ); // Mario Kart World
        await _categoryService.addGameToCategory(
          createdCategories[3].id!,
          createdGames[20].id!,
        ); // Sonic Racing: CrossWorlds
        await _categoryService.addGameToCategory(
          createdCategories[3].id!,
          createdGames[21].id!,
        ); // Split Fiction

        // Best Independent Game (index 4)
        await _categoryService.addGameToCategory(
          createdCategories[4].id!,
          createdGames[1].id!,
        ); // Absolum
        await _categoryService.addGameToCategory(
          createdCategories[4].id!,
          createdGames[3].id!,
        ); // Ball x Pit
        await _categoryService.addGameToCategory(
          createdCategories[4].id!,
          createdGames[4].id!,
        ); // Blue Prince
        await _categoryService.addGameToCategory(
          createdCategories[4].id!,
          createdGames[6].id!,
        ); // Clair Obscur
        await _categoryService.addGameToCategory(
          createdCategories[4].id!,
          createdGames[11].id!,
        ); // Hades II
        await _categoryService.addGameToCategory(
          createdCategories[4].id!,
          createdGames[12].id!,
        ); // Hollow Knight: Silksong

        // Best Fighting Game (index 5)
        await _categoryService.addGameToCategory(
          createdCategories[5].id!,
          createdGames[0].id!,
        ); // 2XKO
        await _categoryService.addGameToCategory(
          createdCategories[5].id!,
          createdGames[5].id!,
        ); // Capcom Fighting Collection 2
        await _categoryService.addGameToCategory(
          createdCategories[5].id!,
          createdGames[9].id!,
        ); // Fatal Fury
        await _categoryService.addGameToCategory(
          createdCategories[5].id!,
          createdGames[18].id!,
        ); // Mortal Kombat: Legacy
        await _categoryService.addGameToCategory(
          createdCategories[5].id!,
          createdGames[23].id!,
        ); // Virtua Fighter 5
      }

      debugPrint('Database seeded successfully');
    } catch (e) {
      debugPrint('Error seeding database: $e');
    }
  }

  Future<void> _ensureCategoryDatesUpdated(int year) async {
    try {
      final categories = await _categoryService.getAllCategories(
        activeOnly: false,
      );
      for (final category in categories) {
        final newDate = DateTime(year, 12, 31).toIso8601String();
        if (category.date != newDate) {
          final updated = category.copyWith(date: newDate);
          await _categoryService.updateCategory(updated);
        }
      }
    } catch (e) {
      debugPrint('Error updating category dates: $e');
    }
  }
}
