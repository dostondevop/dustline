class_name Words
## Every text the player can see: English|Russian|Uzbek. %s and %d stand for names and numbers, in the same order in all three.
const LIST := """
Battle|Бой|Jang
Network game|Игра по сети|Tarmoq o‘yini
Settings|Настройки|Sozlamalar
Exit|Выход|Chiqish
Exit to Windows?|Выйти в Windows?|Windows’ga chiqilsinmi?
Yes|Да|Ha
No|Нет|Yo‘q
Map generator|Генератор карт|Xarita yaratish
Season|Сезон|Fasl
Spring|Весна|Bahor
Summer|Лето|Yoz
Autumn|Осень|Kuz
Winter|Зима|Qish
Time|Время|Vaqt
Morning|Утро|Tong
Day|День|Kun
Evening|Вечер|Oqshom
Dusk|Сумерки|G‘ira-shira
Night|Ночь|Tun
Changing|Меняется|O‘zgaradi
Players|Игроки|O‘yinchilar
Ground|Местность|Yer turi
Area|Застройка|Hudud
Water|Вода|Suv
Heights|Рельеф|Balandlik
Trees|Деревья|Daraxtlar
Desert|Пустыня|Cho‘l
Green land|Зелёная|Yashil yer
Countryside|Сельская|Qishloq yeri
Villages|Деревни|Qishloqlar
City|Город|Shahar
Industry|Заводы|Sanoat
None|Нет|Yo‘q
River|Река|Daryo
Lakes|Озёра|Ko‘llar
Sea|Море|Dengiz
Flat|Равнина|Tekis
Hills|Холмы|Tepaliklar
Mountains|Горы|Tog‘lar
Open|Открыто|Ochiq
Groves|Рощи|Daraxtzor
Forest|Лес|O‘rmon
Number|Номер|Raqam
Another map|Другая карта|Boshqa xarita
Ready-made maps|Готовые карты|Tayyor xaritalar
New map|Новая карта|Yangi xarita
%s  (%d)|%s  (%d)|%s  (%d)
Broken River|Бурная река|Notinch daryo
Dust Valley|Пыльная долина|Changli vodiy
Crossroads|Перекрёсток|Chorraha
Highland Pass|Горный перевал|Tog‘ dovoni
Storm Coast|Берег бурь|Bo‘ronli qirg‘oq
The Long Front|Длинный фронт|Uzun front
Iron Ring|Железное кольцо|Temir halqa
Two bridges, one ford and a town on each bank.|Два моста, брод и по городку на каждом берегу.|Ikki ko‘prik, bitta kechuv va har qirg‘oqda bittadan shaharcha.
Open desert around one high plateau. Hold it and your guns reach far.|Открытая пустыня вокруг высокого плато. Удержите его, и орудия достанут далеко.|Baland yassi tog‘ atrofida ochiq cho‘l. Uni egallasangiz, to‘plaringiz uzoqqa yetadi.
Four corners and one city in the middle that everybody wants.|Четыре угла и город в центре, который нужен всем.|To‘rt burchak va o‘rtada hammaga kerak bo‘lgan shahar.
Mountains split the map. Three narrow passes decide the battle.|Горы делят карту. Исход боя решают три узких перевала.|Tog‘lar xaritani bo‘ladi. Jang taqdirini uchta tor dovon hal qiladi.
A sea channel between two shores. Ships can shell both.|Пролив между двумя берегами. Корабли обстреливают оба.|Ikki qirg‘oq orasidagi bo‘g‘oz. Kemalar ikkalasini ham o‘qqa tuta oladi.
Four against four across one great river with four bridges.|Четверо против четверых через большую реку с четырьмя мостами.|To‘rt ko‘prikli katta daryo bo‘ylab to‘rtga to‘rt.
Eight bases in a circle around a lake. Good for everyone against everyone.|Восемь баз по кругу у озера. Хороша для боя каждый за себя.|Ko‘l atrofida sakkizta baza. Har kim o‘zi uchun jang qilishga qulay.
Mud: vehicles are slower off the road. Rivers are high, fords are closed.|Грязь: техника медленнее вне дорог. Реки полноводны, броды закрыты.|Loy: texnika yo‘ldan tashqarida sekin. Daryolar to‘la, kechuvlar yopiq.
Dry and clear: everyone sees farther, but vehicles raise big dust clouds.|Сухо и ясно: все видят дальше, но техника поднимает пыль.|Quruq va ochiq: hamma uzoqroq ko‘radi, lekin texnika chang ko‘taradi.
Morning fog: everyone sees less far.|Утренний туман: все видят хуже.|Tonggi tuman: hamma yaqinroq ko‘radi.
Snow: vehicles are slower off the road. Rivers and lakes freeze, so armies can cross the ice.|Снег: техника медленнее вне дорог. Реки и озёра замерзают, армии идут по льду.|Qor: texnika yo‘ldan tashqarida sekin. Daryo va ko‘llar muzlaydi, muz ustidan o‘tish mumkin.
Night: units see less far. Lamps are on near your own buildings and off everywhere else.|Ночь: войска видят хуже. Фонари горят у ваших зданий, а в других местах погашены.|Tun: askarlar yaqinroq ko‘radi. Chiroqlar faqat o‘z binolaringiz yonida yonadi.
Opponents|Противники|Raqiblar
Teams|Команды|Jamoalar
Everyone alone|Каждый сам за себя|Har kim o‘zi uchun
Two teams|Две команды|Ikki jamoa
Strength|Сложность|Kuchi
Easy|Легко|Oson
Normal|Обычно|O‘rtacha
Hard|Трудно|Qiyin
Brutal|Жестоко|Shafqatsiz
Start|Начать|Boshlash
For PCs and laptops on the same network. One person hosts, the others join.|Для компьютеров в одной сети. Один создаёт игру, остальные входят.|Bitta tarmoqdagi kompyuterlar uchun. Bir kishi o‘yin ochadi, boshqalar qo‘shiladi.
Your name|Ваше имя|Ismingiz
Player|Игрок|O‘yinchi
Host a game|Создать игру|O‘yin ochish
Games found|Найденные игры|Topilgan o‘yinlar
Or address|Или адрес|Yoki manzil
Join|Войти|Qo‘shilish
Searching...|Поиск...|Qidirilmoqda...
%s     %s     %d of %d players|%s     %s     игроков: %d из %d|%s     %s     o‘yinchilar: %d / %d
Could not open a game. Another program is using port %d|Не удалось создать игру. Порт %d занят другой программой|O‘yin ochilmadi. %d-portni boshqa dastur band qilgan
Connecting to %s...|Подключение к %s...|%s ga ulanmoqda...
%s's game|Игра: %s|O‘yin: %s
Computer|Компьютер|Kompyuter
Closed|Закрыто|Yopiq
Blue|Синий|Ko‘k
Red|Красный|Qizil
Green|Зелёный|Yashil
Orange|Оранжевый|To‘q sariq
Purple|Фиолетовый|Binafsha
Teal|Бирюзовый|Feruza
Yellow|Жёлтый|Sariq
Pink|Розовый|Pushti
Team %d|Команда %d|Jamoa %d
Ready|Готов|Tayyor
Not ready|Не готов|Tayyor emas
If a friend does not see this game, they can type: %s|Если друг не видит игру, пусть введёт адрес: %s|Do‘stingiz o‘yinni ko‘rmasa, shu manzilni yozsin: %s
Leave|Выйти|Chiqish
Waiting for another player|Ждём ещё одного игрока|Yana bir o‘yinchi kutilmoqda
Everyone is on the same team|Все в одной команде|Hamma bitta jamoada
Waiting for %s to be ready|Ждём готовности: %s|Tayyor bo‘lishi kutilmoqda: %s
The host closed the game or the connection was lost|Хозяин закрыл игру или связь прервалась|O‘yin egasi uni yopdi yoki aloqa uzildi
The host closed the game|Хозяин закрыл игру|O‘yin egasi uni yopdi
The new map is too small for everyone|Новая карта слишком мала для всех|Yangi xarita hammaga yetmaydi
The two PCs have different versions of the game|На компьютерах разные версии игры|Kompyuterlarda o‘yin versiyalari har xil
That game has already started|Эта игра уже началась|Bu o‘yin boshlanib bo‘lgan
That game is full|В этой игре нет мест|Bu o‘yinda joy yo‘q
Loading %s|Загрузка: %s|Yuklanmoqda: %s
Waiting for the others|Ждём остальных|Boshqalar kutilmoqda
Game|Игра|O‘yin
Mods|Дополнения|Qo‘shimchalar
Controls|Управление|Boshqaruv
Language|Язык|Til
Graphics|Графика|Grafika
Low|Низкая|Past
Medium|Средняя|O‘rta
High|Высокая|Yuqori
Ultra|Ультра|Ultra
Low and Medium run on PCs without a gaming graphics card. High and Ultra need one: real beams of light, reflections, softer shadows, denser grass and smoke.|Низкая и средняя идут без игровой видеокарты. Для высокой и ультра она нужна: лучи света, отражения, мягкие тени, густая трава и дым.|Past va O‘rta o‘yin videokartasisiz ham ishlaydi. Yuqori va Ultra uchun u kerak: yorug‘lik nurlari, akslar, yumshoq soyalar, qalin o‘t va tutun.
Restart now to use it|Перезапустить сейчас|Hozir qayta ishga tushirish
3D resolution|Разрешение 3D|3D aniqligi
Lower is faster. Text stays sharp.|Меньше значит быстрее. Текст остаётся чётким.|Past bo‘lsa tezroq. Yozuvlar aniq qoladi.
Frame limit|Предел кадров|Kadrlar chegarasi
Full screen|Полный экран|To‘liq ekran
Volume|Громкость|Ovoz
Voices|Голоса|Ovozlar
Soldiers answer over the radio in your language|Солдаты отвечают по рации на вашем языке|Askarlar ratsiya orqali tilingizda javob beradi
On|Вкл.|Yoniq
Off|Выкл.|O‘chiq
Rebuilt from the add-ons in your own game folder. Turn any of them on or off, also during a battle.|Включайте и выключайте в любой момент, даже во время боя.|Istalgan vaqtda, jang paytida ham yoqish yoki o‘chirish mumkin.
Compact control bar|Компактная панель|Ixcham panel
Smaller command bar, more battlefield|Меньше панель, больше поля боя|Panel kichikroq, jang maydoni kattaroq
Hotkey letters|Буквы клавиш|Tugma harflari
Shows the key on every command button|Показывает клавишу на каждой кнопке|Har bir tugmada klavishni ko‘rsatadi
Range indicators|Дальность стрельбы|Otish masofasi
Weapon range rings on selected units|Круги дальности у выбранных войск|Tanlangan qo‘shinlar atrofida masofa doirasi
Ground insignia|Знаки на земле|Yerdagi belgilar
Star markings under selected units|Звёзды под выбранными войсками|Tanlangan qo‘shinlar ostida yulduz
Edge scrolling|Прокрутка у края|Chetda siljitish
Move the camera at the screen edge|Камера движется у края экрана|Kamera ekran chetida siljiydi
Match info panel|Сводка боя|Jang ma’lumoti
FPS, army size and income per minute|Кадры, размер армии и доход в минуту|Kadrlar, qo‘shin soni va bir daqiqalik daromad
Left click or drag|Левая кнопка или рамка|Chap tugma yoki ramka
Select. A double click selects all of that type on screen|Выбор. Двойной щелчок выбирает всех этого типа на экране|Tanlash. Ikki marta bosish shu turdagilarning hammasini tanlaydi
Right click|Правая кнопка|O‘ng tugma
Move, attack, enter, build, repair, collect, or set a rally point|Идти, атаковать, войти, строить, чинить, собирать, точка сбора|Yurish, hujum, kirish, qurish, ta’mirlash, yig‘ish, to‘planish joyi
A, then click|A, затем щелчок|A, keyin bosish
Move and attack everything on the way|Идти и атаковать всё на пути|Yurib, yo‘ldagi hammaga hujum qilish
S|S|S
Stop|Стоп|To‘xtash
Mouse wheel|Колесо мыши|Sichqoncha g‘ildiragi
Zoom to the pointer, from the whole front to one soldier|Масштаб к указателю: от всего фронта до одного солдата|Ko‘rsatkichga yaqinlashish: butun frontdan bitta askargacha
Arrow keys, screen edge, middle drag|Стрелки, край экрана, средняя кнопка|Strelkalar, ekran cheti, o‘rta tugma
Move the camera. Shift + middle drag, or Q and E with nothing selected, turns it|Движение камеры. Поворот: Shift и средняя кнопка, или Q и E без выбора|Kamerani siljitish. Burish: Shift va o‘rta tugma, yoki tanlovsiz Q va E
Ctrl + 1 to 9|Ctrl + 1–9|Ctrl + 1–9
Save a group. The number selects it, twice jumps to it|Сохранить группу. Цифра выбирает её, дважды переносит к ней|Guruhni saqlash. Raqam uni tanlaydi, ikki marta bosish unga o‘tadi
Space|Пробел|Probel
Jump to the last alert|К последней тревоге|Oxirgi xabar joyiga o‘tish
F with a drone operator|F с оператором дрона|Dron operatori bilan F
Fly an FPV drone: mouse steers, W and S speed, click explodes|Полёт на FPV-дроне: мышь рулит, W и S скорость, щелчок взрывает|FPV dronni uchirish: sichqoncha boshqaradi, W va S tezlik, bosish portlatadi
Tab while placing|Tab при установке|Joylashtirishda Tab
Turn the building|Повернуть здание|Binoni burish
Z   X   C|Z   X   C|Z   X   C
Support powers|Поддержка|Yordam kuchlari
Ctrl + right click|Ctrl + правая кнопка|Ctrl + o‘ng tugma
Attack move, or attack a house|Идти с боем или атаковать дом|Jang bilan yurish yoki uyga hujum
Esc|Esc|Esc
Del|Del|Del
Cancel, or open the menu to leave|Отмена или меню для выхода|Bekor qilish yoki chiqish menyusi
Done|Готово|Tayyor
Digger|Экскаватор|Ekskavator
Rifle team|Стрелки|O‘qchilar
Rocket team|Гранатомётчики|Granatachilar
Drone operator|Оператор дрона|Dron operatori
Supply truck|Грузовик|Yuk mashinasi
Gun truck|Пулемётный джип|Pulemyotli jip
Battle tank|Танк|Tank
Howitzer|Гаубица|Gaubitsa
Air defence|ПВО|HHM
Attack helicopter|Вертолёт|Vertolyot
Strike jet|Штурмовик|Shturmovik
Patrol boat|Катер|Kater
Destroyer|Эсминец|Esminets
Command post|Штаб|Shtab
Generator|Генератор|Generator
Supply depot|Склад|Ombor
Barracks|Казарма|Kazarma
Vehicle factory|Завод техники|Texnika zavodi
Drone post|Пост дронов|Dron posti
Gun tower|Вышка|Minora
Missile site|Ракеты ПВО|HHM raketalari
Trench|Окоп|Okop
Fire trench|Стрелковый окоп|O‘qchi okopi
Communication trench|Ход сообщения|Aloqa yo‘li
Drag a line    Tab: %s    Shift keeps building|Проведите линию    Tab: %s    Shift: строить ещё|Chiziq torting    Tab: %s    Shift: yana qurish
Zigzag|Зигзаг|Ilon izi
Straight|Прямая|To‘g‘ri
Free line|Свободная линия|Erkin chiziq
Ring|Кольцо|Halqa
Bunker|Бункер|Bunker
Airfield|Аэродром|Aerodrom
Shipyard|Верфь|Kemasozlik
Supply drop|Сброс груза|Yuk tashlash
Airstrike|Авиаудар|Havo zarbasi
Drone swarm|Рой дронов|Dronlar to‘dasi
Veteran|Ветеран|Tajribali
Elite|Элита|Saralangan
Hero|Герой|Qahramon
Builds and repairs|Строит и чинит|Quradi va ta’mirlaydi
Four soldiers. Can take towns|Четыре бойца. Захватывают города|To‘rt askar. Shaharlarni egallaydi
Two soldiers. Strong against vehicles|Два бойца. Сильны против техники|Ikki askar. Texnikaga qarshi kuchli
Launches FPV bombs. Press F to fly one yourself|Запускает FPV-дроны. Нажмите F, чтобы лететь самому|FPV dronlar uchiradi. O‘zingiz uchirish uchun F ni bosing
Collects supplies by itself|Сам собирает припасы|Yuklarni o‘zi yig‘adi
Fast. Strong against infantry|Быстрый. Силён против пехоты|Tez. Piyodalarga qarshi kuchli
Heavy armour and a big gun|Толстая броня и мощная пушка|Qalin zirh va kuchli to‘p
Shells targets far away|Обстреливает дальние цели|Uzoq nishonlarni o‘qqa tutadi
Missiles against aircraft and drones|Ракеты против авиации и дронов|Samolyot va dronlarga qarshi raketalar
Fires rocket salvos. Fears air defence|Бьёт залпами ракет. Боится ПВО|Raketalar bilan zarba beradi. HHMdan qo‘rqadi
Hits one target hard, then flies home to rearm|Сильно бьёт одну цель и летит перезаряжаться|Bitta nishonga qattiq zarba berib, qurollanishga qaytadi
Fast. Guns down infantry, drones and aircraft|Быстрый. Бьёт пехоту, дроны и авиацию|Tez. Piyoda, dron va samolyotlarni uradi
Heavy guns that reach deep inland|Тяжёлые орудия достают далеко вглубь берега|Og‘ir to‘plari quruqlik ichkarisiga yetadi
Trains diggers|Выпускает экскаваторы|Ekskavator chiqaradi
Gives 6 power|Даёт 6 энергии|6 quvvat beradi
Trucks deliver here|Сюда везут припасы|Yuklar shu yerga keltiriladi
Trains infantry|Готовит пехоту|Piyoda tayyorlaydi
Builds vehicles|Выпускает технику|Texnika chiqaradi
Unlocks drone operators|Открывает операторов дронов|Dron operatorlarini ochadi
Shoots nearby enemies|Стреляет по врагам рядом|Yaqindagi dushmanlarni otadi
Shoots down aircraft and drones|Сбивает авиацию и дроны|Samolyot va dronlarni urib tushiradi
Eight soldiers fight from it, well covered. Vehicles can cross|Укрывает восемь бойцов. Техника может переехать|Sakkiz askarni himoya qiladi. Texnika ustidan o‘ta oladi
Six soldiers fire from inside thick concrete|Шесть бойцов стреляют из-за толстого бетона|Olti askar qalin beton ichidan otadi
Helicopters and jets|Вертолёты и самолёты|Vertolyot va samolyotlar
Boats and ships. Must stand at deep water|Катера и корабли. Ставится у глубокой воды|Kater va kemalar. Chuqur suv yonida quriladi
Delivers $1500 of supplies|Доставляет припасы на $1500|$1500 lik yuk yetkazadi
A line of bombs|Полоса бомб|Bombalar qatori
Six drones attack an area|Шесть дронов атакуют район|Olti dron hududga hujum qiladi
Power %+d|Энергия %+d|Quvvat %+d
Needs: %s|Нужно: %s|Kerak: %s
Power  %d / %d|Энергия  %d / %d|Quvvat  %d / %d
Rank %d|Звание %d|Daraja %d
points to spend: %d|очков: %d|ochko: %d
%d fps|%d к/с|%d k/s
%d units|войск: %d|qo‘shin: %d
+$%d a minute|+$%d в минуту|daqiqasiga +$%d
%d destroyed|уничтожено: %d|yo‘q qilindi: %d
%d lost|потеряно: %d|yo‘qotildi: %d
towns %d / %d|города: %d / %d|shaharlar: %d / %d
defeated|разбит|mag‘lub
ally|союзник|ittifoqchi
Next:|Дальше:|Keyingi:
Goal:|Цель:|Maqsad:
Select a digger (yellow) and build a Generator|Выберите жёлтый экскаватор и постройте генератор|Sariq ekskavatorni tanlab, generator quring
Build a Supply depot close to the crates|Постройте склад рядом с ящиками|Yashiklar yonida ombor quring
Build a Barracks and train a Rifle team|Постройте казарму и наберите стрелков|Kazarma qurib, o‘qchilar tayyorlang
Send riflemen to a flag to take the town|Отправьте стрелков к флагу, чтобы занять город|Shaharni olish uchun o‘qchilarni bayroqqa yuboring
Build a Vehicle factory|Постройте завод техники|Texnika zavodini quring
Destroy every enemy building|Уничтожьте все здания врага|Dushmanning barcha binolarini yo‘q qiling
unlock (%d)|открыть (%d)|ochish (%d)
%d / %d health|прочность %d / %d|holati %d / %d
In a trench|В окопе|Okopda
Inside|Внутри|Ichkarida
In cover|В укрытии|Panada
Under construction  %d %%|Строится  %d %%|Qurilmoqda  %d %%
Damage %d|Урон %d|Zarar %d
Range %d m|Дальность %d м|Masofa %d m
Speed %d km/h|Скорость %d км/ч|Tezlik %d km/soat
Sight %d m|Обзор %d м|Ko‘rish %d m
Kills %d|Уничтожил: %d|Yo‘q qildi: %d
Click to cancel and get the money back|Щёлкните, чтобы отменить и вернуть деньги|Bekor qilib, pulni qaytarish uchun bosing
Everyone out|Всем выйти|Hamma chiqsin
Soldiers leave|Солдаты выходят|Askarlar chiqadi
Sell|Продать|Sotish
Cancel|Отмена|Bekor qilish
Get part of the cost back|Вернуть часть цены|Narxining bir qismi qaytadi
Attack move|Идти с боем|Jang bilan yurish
Fight everything on the way|Атаковать всё на пути|Yo‘ldagi hammaga hujum
Stop and hold here|Остановиться и держать место|To‘xtab, joyni ushlash
Come out of the building or trench|Выйти из здания или окопа|Bino yoki okopdan chiqish
Fly FPV|Лететь на FPV|FPV uchirish
Fly the drone yourself. Ready every %d seconds|Управляйте дроном сами. Готов каждые %d секунд|Dronni o‘zingiz uchiring. Har %d soniyada tayyor
Auto: on|Авто: вкл.|Avto: yoniq
Auto: off|Авто: выкл.|Avto: o‘chiq
Operators launch drones by themselves|Операторы сами запускают дроны|Operatorlar dronlarni o‘zi uchiradi
Reverse|Задний ход|Orqaga
Drive backwards with the front armour to the enemy|Ехать назад, лобовой бронёй к врагу|Old zirhini dushmanga qaratib orqaga yurish
Reverse to where? The front keeps facing the enemy|Куда отъехать? Лоб остаётся к врагу|Qayerga chekinish? Oldi dushmanga qarab turadi
Select a unit to see what it sees|Выберите отряд, чтобы увидеть его обзор|Nimani ko‘rishini bilish uchun birlikni tanlang
Blue: seen     Green: can also be shot at|Синее: видно     Зелёное: можно обстрелять|Ko‘k: ko‘rinadi     Yashil: o‘qqa tutsa bo‘ladi
Hold right button and drag|Правая кнопка и потянуть|O‘ng tugmani bosib torting
Move there and turn to face the way you drag|Идти туда и повернуться, куда тянете|U yerga borib, tortilgan tomonga buriladi
R, then click|R, затем щелчок|R, so‘ng bosing
Reverse: back away with the front armour to the enemy|Задний ход: отъехать лобовой бронёй к врагу|Orqaga: old zirhini dushmanga qaratib chekinish
Hold W|Держать W|W ni bosib turing
Vision view: the ground your selected units really see and can shoot at|Обзор: что выбранные отряды видят и могут обстрелять|Ko‘rish: tanlangan birliklar ko‘radigan va o‘qqa tutadigan yer
Attack where?|Куда атаковать?|Qayerga hujum?
%s: click the target|%s: укажите цель|%s: nishonni ko‘rsating
Click to build    Tab turns it    Shift keeps building|Щелчок строит    Tab поворачивает    Shift строит дальше|Bosish quradi    Tab buradi    Shift yana quradi
NO SIGNAL|НЕТ СИГНАЛА|SIGNAL YO‘Q
LOW BATTERY|БАТАРЕЯ САДИТСЯ|BATAREYA KAM
WEAK SIGNAL|СЛАБЫЙ СИГНАЛ|SIGNAL KUCHSIZ
Mouse steers   W S speed   Click explodes   Esc autopilot|Мышь рулит   W S скорость   Щелчок взрывает   Esc автопилот|Sichqoncha boshqaradi   W S tezlik   Bosish portlatadi   Esc avtopilot
Not enough money|Не хватает денег|Pul yetarli emas
Build this first: %s|Сначала постройте: %s|Avval quring: %s
Can't build there|Здесь строить нельзя|Bu yerda qurib bo‘lmaydi
A shipyard needs deep water next to it|Верфи нужна глубокая вода рядом|Kemasozlikka yonida chuqur suv kerak
Town captured: +$%d a minute|Город взят: +$%d в минуту|Shahar olindi: daqiqasiga +$%d
%s took one of your towns|Ваш город захвачен: %s|Shahringiz egallandi: %s
%s is defeated|Разгромлен: %s|Mag‘lub bo‘ldi: %s
Under attack: %s|Под атакой: %s|Hujum ostida: %s
Lost: %s|Потеряно: %s|Yo‘qotildi: %s
Enemy building destroyed: %s|Здание врага уничтожено: %s|Dushman binosi yo‘q qilindi: %s
Supply drop: $500 to whoever gets there first|Сброс груза: $500 тому, кто успеет первым|Yuk tashlandi: birinchi yetgan $500 oladi
+$%d supplies|Припасы: +$%d|Yuklar: +$%d
Your army is full (%d units)|Армия заполнена (войск: %d)|Qo‘shin to‘ldi (%d ta)
%s left. The computer takes over|%s: вышел из игры. Командует компьютер|%s o‘yindan chiqdi. O‘rniga kompyuter
%s finished|Построено: %s|Qurildi: %s
+$%d from the wreck|С обломков: +$%d|Qoldiqlardan: +$%d
Promoted to rank %d: you have a point to spend|Новое звание %d: есть очко для поддержки|Yangi daraja %d: yordam uchun ochko bor
%s is now %s|%s: теперь %s|%s: endi %s
Enemy airstrike incoming|Вражеский авиаудар|Dushman havo zarbasi
Enemy drone swarm|Вражеский рой дронов|Dushman dronlar to‘dasi
You|Вы|Siz
Computer %d|Компьютер %d|Kompyuter %d
Could not reach that PC. Check that the host's firewall allows Dustline|Нет связи с тем компьютером. Проверьте, что его брандмауэр пропускает Dustline|U kompyuterga ulanib bo‘lmadi. Uning brandmaueri Dustline’ga ruxsat berganini tekshiring
Continue|Продолжить|Davom etish
Restart|Заново|Qaytadan
Restart this battle?|Начать бой заново?|Jang qaytadan boshlansinmi?
Main menu|Главное меню|Bosh menyu
Leave this battle?|Выйти из боя?|Jangdan chiqilsinmi?
Leave this battle? The computer takes over your army.|Выйти из боя? Вашей армией займётся компьютер.|Jangdan chiqilsinmi? Qo‘shiningizni kompyuter boshqaradi.
Exit game|Выйти из игры|O‘yindan chiqish
Menu|Меню|Menyu
Paused|Пауза|Pauza
The battle goes on|Бой продолжается|Jang davom etmoqda
Play again|Сыграть ещё|Yana o‘ynash
Victory|Победа|G‘alaba
Defeat|Поражение|Mag‘lubiyat
Battle time  %s|Время боя  %s|Jang vaqti  %s
Trained|Создано|Tayyorlandi
Destroyed|Уничтожено|Yo‘q qilindi
Lost|Потеряно|Yo‘qotildi
Buildings|Снесено зданий|Binolar buzildi
Towns taken|Взято городов|Olingan shaharlar
Earned|Доход|Daromad
"""
