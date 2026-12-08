// Підключаємо бібліотеку Material — готові віджети Flutter
// (кнопки, списки, поля введення, теми оформлення тощо).
import 'package:flutter/material.dart';

// Точка входу програми: з функції main() починається виконання.
// runApp() запускає застосунок і показує на екрані віджет LibraryApp.
void main() => runApp(const LibraryApp());

// ===================================================================
// LibraryApp — кореневий (головний) віджет застосунку.
// StatelessWidget означає, що він не має власного стану і не змінюється.
// ===================================================================
class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  // Метод build() описує, що саме треба намалювати на екрані.
  @override
  Widget build(BuildContext context) {
    // MaterialApp — обгортка, яка задає загальні налаштування застосунку.
    return MaterialApp(
      debugShowCheckedModeBanner: false, // прибирає стрічку «DEBUG» у куті
      title: 'Бібліотека', // назва застосунку (видно на вкладці браузера)
      // Тема оформлення: кольори генеруються з коричневого кольору.
      theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
      home: const LibraryPage(), // перший (головний) екран застосунку
    );
  }
}

// ===================================================================
// Book — модель (опис) однієї книги.
// Це звичайний клас для зберігання даних, а не віджет.
// ===================================================================
class Book {
  final String title; // назва книги
  final String author; // автор книги
  final String imageUrl; // адреса картинки-обкладинки в інтернеті
  bool isFavorite; // чи додана книга в обране (сердечко); може змінюватися

  // Конструктор: створює книгу із заданими даними.
  // required — ці параметри обов'язкові; isFavorite за замовчуванням false.
  Book({
    required this.title,
    required this.author,
    required this.imageUrl,
    this.isFavorite = false,
  });
}

// ===================================================================
// LibraryPage — головний екран зі списком книг.
// StatefulWidget — віджет зі станом: його вміст може змінюватися
// (додаються книги, змінюється вибрана книга).
// ===================================================================
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  // Створюємо об'єкт стану, у якому зберігаються всі змінні екрана.
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

// Клас стану екрана: тут лежать дані та логіка роботи.
class _LibraryPageState extends State<LibraryPage> {
  // Список книг, які показуються в ListView (на старті — 6 штук).
  // Картинки беруться з сервісу picsum.photos (випадкові фото за ключем).
  final List<Book> _books = [
    Book(title: 'Кобзар', author: 'Тарас Шевченко', imageUrl: 'https://picsum.photos/seed/kobzar/100/150'),
    Book(title: 'Лісова пісня', author: 'Леся Українка', imageUrl: 'https://picsum.photos/seed/lisova/100/150'),
    Book(title: 'Захар Беркут', author: 'Іван Франко', imageUrl: 'https://picsum.photos/seed/berkut/100/150'),
    Book(title: 'Тигролови', author: 'Іван Багряний', imageUrl: 'https://picsum.photos/seed/tyhrolovy/100/150'),
    Book(title: 'Місто', author: 'Валер\'ян Підмогильний', imageUrl: 'https://picsum.photos/seed/misto/100/150'),
    Book(title: 'Intermezzo', author: 'Михайло Коцюбинський', imageUrl: 'https://picsum.photos/seed/intermezzo/100/150'),
  ];

  // Номер (індекс) вибраної книги у списку.
  // null — означає, що жодна книга ще не вибрана.
  int? _selected;

  // Контролери полів введення: через них читаємо та очищаємо текст у TextField.
  final _titleCtrl = TextEditingController(); // поле «Назва книги»
  final _authorCtrl = TextEditingController(); // поле «Автор»

  // Контролер прокрутки списку: потрібен, щоб програмно
  // прокрутити список до щойно доданої книги.
  final _scrollCtrl = ScrollController();

  // dispose() викликається, коли екран закривається.
  // Звільняємо контролери, щоб не було витоку пам'яті.
  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // -----------------------------------------------------------------
  // Додавання нової книги до списку (викликається кнопкою «+»).
  // -----------------------------------------------------------------
  void _addBook() {
    // Беремо текст із полів і прибираємо зайві пробіли по краях.
    final title = _titleCtrl.text.trim();
    final author = _authorCtrl.text.trim();

    // Якщо назву не введено — показуємо підказку внизу екрана і виходимо.
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введіть назву книги')),
      );
      return;
    }

    // setState() повідомляє Flutter, що дані змінилися
    // і екран треба перемалювати.
    setState(() {
      // Додаємо нову книгу в кінець списку.
      _books.add(Book(
        title: title,
        // Якщо автора не ввели — підставляємо «Невідомий автор».
        author: author.isEmpty ? 'Невідомий автор' : author,
        // Обкладинка генерується за назвою книги.
        imageUrl: 'https://picsum.photos/seed/${Uri.encodeComponent(title)}/100/150',
      ));
      // Одразу робимо нову книгу вибраною.
      _selected = _books.length - 1;
    });

    // Очищаємо поля введення і ховаємо клавіатуру.
    _titleCtrl.clear();
    _authorCtrl.clear();
    FocusScope.of(context).unfocus();

    // Трохи чекаємо, поки список перемалюється з новою книгою,
    // і плавно прокручуємо його в самий кінець, щоб було видно нову книгу.
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent, // крайня права позиція
          duration: const Duration(milliseconds: 400), // тривалість анімації
          curve: Curves.easeOut, // плавне сповільнення в кінці
        );
      }
    });
  }

  // -----------------------------------------------------------------
  // Обкладинка книги заданого розміру (ширина w, висота h).
  // Якщо картинка не завантажилась (немає інтернету) —
  // показується коричневий прямокутник з іконкою книги.
  // -----------------------------------------------------------------
  Widget _cover(Book book, double w, double h) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4), // заокруглені кути
      child: Image.network(
        book.imageUrl, // завантажуємо картинку з інтернету
        width: w,
        height: h,
        fit: BoxFit.cover, // картинка заповнює всю область, обрізаючи зайве
        // Запасний варіант, якщо сталася помилка завантаження.
        errorBuilder: (_, __, ___) => Container(
          width: w,
          height: h,
          color: Colors.brown.shade100,
          child: const Icon(Icons.menu_book, color: Colors.brown),
        ),
      ),
    );
  }

  // -----------------------------------------------------------------
  // Один елемент горизонтального списку (картка книги).
  // Складається з ListTile, розділювача Divider і підпису.
  // i — номер книги у списку _books.
  // -----------------------------------------------------------------
  Widget _buildItem(int i) {
    final book = _books[i]; // книга, яку малюємо
    final isSelected = _selected == i; // чи вибрана саме ця книга

    return SizedBox(
      // У горизонтальному списку ширина не обмежена,
      // тому ListTile обов'язково треба дати фіксовану ширину.
      width: 270,
      child: Card(
        clipBehavior: Clip.antiAlias, // обрізає вміст по заокругленнях картки
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // вміст по центру
          children: [
            // ListTile — стандартний рядок списку.
            ListTile(
              selected: isSelected, // підсвітка, якщо книга вибрана
              // Колір фону вибраного елемента.
              selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
              // leading — віджет ПЕРЕД основним (обкладинка).
              leading: _cover(book, 38, 56),
              // title — основний віджет (назва книги).
              // maxLines + ellipsis: довга назва обрізається з «...».
              title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              // subtitle — другий рядок (автор).
              subtitle: Text(book.author, maxLines: 1, overflow: TextOverflow.ellipsis),
              // trailing — віджет ПІСЛЯ основного (кнопка-сердечко «в обране»).
              trailing: IconButton(
                icon: Icon(
                  // Заповнене сердечко, якщо книга в обраному, інакше — контур.
                  book.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red,
                ),
                // Натискання перемикає стан «в обраному / не в обраному».
                onPressed: () => setState(() => book.isFavorite = !book.isFavorite),
              ),
              // Натискання на рядок робить книгу вибраною.
              onTap: () => setState(() => _selected = i),
            ),
            // Розділювач Divider під ListTile.
            // Padding задає вертикальний відступ зверху і знизу.
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4), // вертикальний відступ
              child: Divider(
                height: 12, // висота області, яку займає розділювач
                thickness: 2, // товщина самої лінії
                color: Colors.brown, // колір лінії
                indent: 16, // горизонтальний відступ зліва
                endIndent: 16, // горизонтальний відступ справа
              ),
            ),
            // Підпис під розділювачем: чи вибрана книга.
            Text(
              isSelected ? 'Вибрано' : 'Натисніть, щоб вибрати',
              style: Theme.of(context).textTheme.bodySmall, // дрібний шрифт
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------------------------------
  // Блок з детальною інформацією про вибрану книгу
  // (велика обкладинка + текст). Показується під списком.
  // -----------------------------------------------------------------
  Widget _buildDetails() {
    // Якщо нічого не вибрано — просто підказка по центру.
    if (_selected == null) {
      return const Center(child: Text('Виберіть книгу зі списку'));
    }
    final book = _books[_selected!]; // ! — ми впевнені, що тут не null

    // SingleChildScrollView дозволяє прокрутити блок,
    // якщо він не вміщається на маленькому екрані.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16), // відступи з усіх боків
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // вирівнювання по верху
        children: [
          _cover(book, 120, 180), // велика обкладинка зліва
          const SizedBox(width: 16), // проміжок між картинкою і текстом
          // Expanded — текст займає весь простір, що залишився справа.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // текст по лівому краю
              children: [
                // Назва великим шрифтом.
                Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8), // вертикальний проміжок
                Text('Автор: ${book.author}'),
                Text('Номер у списку: ${_selected! + 1} з ${_books.length}'),
                Text(book.isFavorite ? 'Додано до обраного' : 'Не в обраному'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------------
  // Нижня панель для додавання книги:
  // два поля TextField (назва, автор) і кнопка «+».
  // -----------------------------------------------------------------
  Widget _buildInput() {
    // SafeArea не дає панелі залізти під системні елементи телефону.
    return SafeArea(
      top: false, // зверху відступ не потрібен
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Поле «Назва книги» (займає половину вільної ширини).
            Expanded(
              child: TextField(
                controller: _titleCtrl, // зв'язок із контролером
                // Кнопка «Далі» на клавіатурі переводить на наступне поле.
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Назва книги', // підпис поля
                  border: OutlineInputBorder(), // рамка навколо поля
                ),
              ),
            ),
            const SizedBox(width: 8), // проміжок між полями
            // Поле «Автор».
            Expanded(
              child: TextField(
                controller: _authorCtrl,
                // Натискання Enter у цьому полі теж додає книгу.
                onSubmitted: (_) => _addBook(),
                decoration: const InputDecoration(
                  labelText: 'Автор',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Кругла кнопка «+», яка додає книгу.
            IconButton.filled(
              onPressed: _addBook,
              icon: const Icon(Icons.add),
              tooltip: 'Додати книгу', // підказка при наведенні мишки
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------------------------------
  // Збираємо весь екран із частин, описаних вище.
  // -----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    // Scaffold — базовий каркас екрана: верхня панель + тіло.
    return Scaffold(
      appBar: AppBar(title: const Text('Бібліотека')), // верхня панель із заголовком
      // Column розташовує елементи один під одним (зверху вниз).
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, // розтягнути на всю ширину
        children: [
          // Заголовок над списком із кількістю книг.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), // ліво, верх, право, низ
            child: Text(
              'Книги (${_books.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          // Горизонтальний ListView. SizedBox задає йому висоту,
          // бо горизонтальний список не знає, якої висоти бути.
          SizedBox(
            height: 150,
            // ListView.separated автоматично вставляє розділювач
            // МІЖ сусідніми елементами списку.
            child: ListView.separated(
              controller: _scrollCtrl, // для програмної прокрутки
              scrollDirection: Axis.horizontal, // гортання вліво-вправо
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: _books.length, // скільки елементів у списку
              // Як малювати кожен елемент.
              itemBuilder: (context, i) => _buildItem(i),
              // Що ставити між елементами: вертикальна лінія,
              // бо список горизонтальний.
              separatorBuilder: (context, i) => const VerticalDivider(
                width: 16, // ширина області розділювача
                thickness: 1, // товщина лінії
                indent: 20, // відступ зверху
                endIndent: 20, // відступ знизу
                color: Colors.grey, // колір лінії
              ),
            ),
          ),
          // Горизонтальна лінія, що відділяє список від деталей.
          const Divider(height: 24, thickness: 1, indent: 16, endIndent: 16),
          // Expanded — блок деталей займає все вільне місце по висоті.
          Expanded(child: _buildDetails()),
          // Панель додавання книги в самому низу.
          _buildInput(),
        ],
      ),
    );
  }
}
