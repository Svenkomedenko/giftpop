// ============================================================
//  POPIS PROIZVODA – ovdje mijenjaš proizvode! / PRODUCT LIST – edit products here!
//  Za dodavanje novog proizvoda kopiraj jedan blok { ... },
//  promijeni tekst (hr i en), cijenu, sliku i video.
//  cijena = broj u eurima (npr. 12.99)
//  naziv / opis / oznaka = hrvatski,  nazivEn / opisEn / oznakaEn = engleski
//  videoHr / videoEn = video za sekciju "Pogledaj video" (može ostati prazno "")
//  Ako engleski tekst nedostaje, prikazuje se hrvatski.
// ============================================================
const PRODUCTS = [
  {
    id: 1,
    naziv: "Dugin papir za grebanje (sa štapićem)",
    nazivEn: "Rainbow scratch art paper set with stylus",
    opis: "Zagrebite crni papir drvenim štapićem i ispod se pojavi prekrasna duga! 🌈 Kreativna zabava bez boja i bez nereda – savršen poklon za djecu.",
    opisEn: "Scratch the black paper with the wooden stylus and a beautiful rainbow appears underneath! 🌈 Creative fun with no paint and no mess – the perfect gift for kids.",
    oznaka: "Najbolji poklon",
    oznakaEn: "Best gift",
    cijena: 7.90,
    slika: "img/scratch.jpg",
    videoHr: "video/hr-1-dugin-papir.mp4",
    videoEn: "video/en-1-scratch-paper.mp4",
    posterHr: "img/poster-hr-1-dugin-papir.jpg",
    posterEn: "img/poster-en-1-scratch-paper.jpg"
  },
  {
    id: 2,
    naziv: "Čarobna bojanka s vodom (s vodenom olovkom)",
    nazivEn: "Magic water drawing book with water pen",
    opis: "Napunite olovku vodom i slika se oboji kao čarolijom! 💧🎨 Kad se osuši, može se bojati ponovno. Bez flomastera i bez nereda.",
    opisEn: "Fill the pen with water and the picture colours in like magic! 💧🎨 Once it dries, it can be coloured again. No markers and no mess.",
    oznaka: "Hit na TikToku",
    oznakaEn: "TikTok hit",
    cijena: 11.90,
    slika: "img/waterbook.jpg",
    videoHr: "video/hr-2-carobna-bojanka.mp4",
    videoEn: "video/en-2-magic-water-book.mp4",
    posterHr: "img/poster-hr-2-carobna-bojanka.jpg",
    posterEn: "img/poster-en-2-magic-water-book.jpg"
  },
  {
    id: 3,
    naziv: "LCD ploča za crtanje za djecu",
    nazivEn: "LCD writing tablet for kids",
    opis: "Crtajte i pišite u boji, a jednim klikom sve izbrišite! ✏️ Bez papira – crtajte iznova i iznova. Odličan poklon za putovanja i kod kuće.",
    opisEn: "Draw and write in colour, then erase everything with one click! ✏️ No paper – draw again and again. A great gift for travel and at home.",
    oznaka: "Najbolji poklon",
    oznakaEn: "Best gift",
    cijena: 15.90,
    slika: "img/lcd.jpg",
    videoHr: "video/hr-3-lcd-ploca.mp4",
    videoEn: "video/en-3-lcd-tablet.mp4",
    posterHr: "img/poster-hr-3-lcd-ploca.jpg",
    posterEn: "img/poster-en-3-lcd-tablet.jpg"
  }
];
