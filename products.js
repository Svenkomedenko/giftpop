// ============================================================
//  PRODUCT LIST – edit products here!
//  To add a new product, copy one { ... } block and change the
//  text, price, image and video.
//  cijena = price as a number in euros (e.g. 12.99)
//  naziv / opis / oznaka = English name / description / badge
//  video / poster = English video and poster for the "Watch the video" section
// ============================================================
const PRODUCTS = [
  {
    id: 1,
    naziv: "Rainbow scratch art paper set with stylus",
    opis: "Scratch the black paper with the wooden stylus and a beautiful rainbow appears underneath! 🌈 Creative fun with no paint and no mess – the perfect gift for kids.",
    oznaka: "Best gift",
    cijena: 7.90,
    slika: "img/scratch.jpg",
    video: "video/en-1-scratch-paper.mp4",
    poster: "img/poster-en-1-scratch-paper.jpg"
  },
  {
    id: 2,
    naziv: "Magic water drawing book with water pen",
    opis: "Fill the pen with water and the picture colours in like magic! 💧🎨 Once it dries, it can be coloured again. No markers and no mess.",
    oznaka: "TikTok hit",
    cijena: 11.90,
    slika: "img/waterbook.jpg",
    video: "video/en-2-magic-water-book.mp4",
    poster: "img/poster-en-2-magic-water-book.jpg"
  },
  {
    id: 3,
    naziv: "LCD writing tablet for kids",
    opis: "Draw and write in colour, then erase everything with one click! ✏️ No paper – draw again and again. A great gift for travel and at home.",
    oznaka: "Best gift",
    cijena: 15.90,
    slika: "img/lcd.jpg",
    video: "video/en-3-lcd-tablet.mp4",
    poster: "img/poster-en-3-lcd-tablet.jpg"
  },
  {
    id: 4,
    naziv: "Squishy Taba cube stress toy",
    opis: "Soft, slow-rising squishy cube that feels amazing to squeeze, stretch and press. A calm, satisfying fidget for school, car rides and quiet time. 🧸",
    oznaka: "TikTok hit",
    cijena: 11.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S347c1e2e88b64e0ebfc1d9a9aa4a9707R.jpg",
    video: "video/p4.mp4",
    poster: "img/poster-p4.jpg"
  },
  {
    id: 5,
    naziv: "Highland cow squishy toy",
    opis: "An adorable fluffy highland cow you can squeeze, squish and cuddle. A cute little stress reliever and a perfect stocking filler. 🐮",
    oznaka: "Trending",
    cijena: 9.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/Sc56c0fd7a9514e74974c4d7ad8e9f9b1A.png",
    video: "video/p5.mp4",
    poster: "img/poster-p5.jpg"
  },
  {
    id: 6,
    naziv: "Watermelon squishy toy",
    opis: "A juicy watermelon slice that squishes and slowly bounces back. Soft, colourful and super satisfying to squeeze. 🍉",
    oznaka: "Trending",
    cijena: 7.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S889d036f72b64a71bbb7d20bd7f498b1x.jpg",
    video: "video/p6.mp4",
    poster: "img/poster-p6.jpg"
  },
  {
    id: 7,
    naziv: "Mini cat paw squishies, 10 pack",
    opis: "Ten tiny, soft cat paw squishies in lovely colours. Squeeze them, collect them, swap them with friends – great for party bags and gifts. 🐾",
    oznaka: "Best gift",
    cijena: 11.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S8c8227fb279c433b90f62ecd682c53e56.jpg",
    video: "video/p7.mp4",
    poster: "img/poster-p7.jpg"
  },
  {
    id: 8,
    naziv: "Infinity cube fidget toy",
    opis: "A clicky cube you can flip and fold again and again. Quiet, pocket-sized fun that keeps busy hands happy. 🎲",
    oznaka: "Fan favourite",
    cijena: 7.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S914d5e7570d14ebcb7a7acfd99758293C.jpg",
    video: "video/p8.mp4",
    poster: "img/poster-p8.jpg"
  },
  {
    id: 9,
    naziv: "Pop tubes sensory toy, 4 pack",
    opis: "Stretch them, twist them, pop them! Colourful bendy tubes that make a fun popping sound and are great for sensory play. 🌈",
    oznaka: "TikTok hit",
    cijena: 7.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S8f4386c4cc4e41cb9cb1a54340cfb273U.jpg",
    video: "video/p9.mp4",
    poster: "img/poster-p9.jpg"
  },
  {
    id: 10,
    naziv: "Keyboard keychain fidget toy",
    opis: "A tiny clicky keyboard you can hang on your bag or keys. Press the keys for a satisfying click anywhere you go. ⌨️",
    oznaka: "Trending",
    cijena: 9.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S254203aaf92e4dfcbd229ef3005d518eQ.jpg",
    video: "video/p10.mp4",
    poster: "img/poster-p10.jpg"
  },
  {
    id: 11,
    naziv: "Origami paper folding kit",
    opis: "Colourful papers with easy ideas to fold animals, flowers and more. A relaxing, creative activity for rainy days. 🦢",
    oznaka: "Best gift",
    cijena: 12.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/Sa2cb5fa9b62a4e60920bcf1ff5f09030s.jpg",
    video: "video/p11.mp4",
    poster: "img/poster-p11.jpg"
  },
  {
    id: 12,
    naziv: "Paper airplane kit, 36 sheets",
    opis: "Fold 36 fun printed sheets into speedy paper planes and see whose flies the farthest! Great for playing indoors and outdoors. ✈️",
    oznaka: "Best gift",
    cijena: 17.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S6d506d6b38b6484ea1cc965923df0c13r.jpg",
    video: "video/p12.mp4",
    poster: "img/poster-p12.jpg"
  },
  {
    id: 13,
    naziv: "Reusable sticker book",
    opis: "Peel, stick and move the stickers again and again to create new scenes. Endless creative play with no mess. 🌟",
    oznaka: "Best gift",
    cijena: 12.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S643f3730d5154f3dac9ba9b15c13bc104.jpg",
    video: "video/p13.mp4",
    poster: "img/poster-p13.jpg"
  },
  {
    id: 14,
    naziv: "Spirograph drawing set",
    opis: "Draw amazing swirling patterns with the gears and wheels. Easy to start and fun to master – a classic creative gift. 🌀",
    oznaka: "Fan favourite",
    cijena: 9.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S97db405bc4304f07b72fbdb7d7c4ab42K.jpg",
    video: "video/p14.mp4",
    poster: "img/poster-p14.jpg"
  },
  {
    id: 15,
    naziv: "Bracelet making kit, 700 pieces",
    opis: "Hundreds of colourful beads and charms to make your own bracelets and necklaces. A creative gift to craft and share with friends. 📿",
    oznaka: "Best gift",
    cijena: 17.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/Se8f6e2a9330d4b8bbe38800277cbd1b9f.jpg",
    video: "video/p15.mp4",
    poster: "img/poster-p15.jpg"
  },
  {
    id: 16,
    naziv: "Hidden objects coloring book",
    opis: "Colour the pictures and search for the hidden objects on every page. Calm, creative fun for home and travel. 🔍",
    oznaka: "Trending",
    cijena: 12.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S1b0cca28e88945cb9dec82e6e841cde4Z.jpg",
    video: "video/p16.mp4",
    poster: "img/poster-p16.jpg"
  },
  {
    id: 17,
    naziv: "Maze activity book, 64 pages",
    opis: "64 pages of mazes from easy to tricky. Find your way through and train your brain – perfect for car rides and quiet afternoons. 🧩",
    oznaka: "Fan favourite",
    cijena: 9.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S73b21e5fb4934894a9c122821ebac731K.jpg",
    video: "video/p17.mp4",
    poster: "img/poster-p17.jpg"
  },
  {
    id: 18,
    naziv: "Angry blob seal plush",
    opis: "A cute grumpy seal plush that is super soft and perfect for hugging. A funny, trendy companion for any bed or backpack. 🦭",
    oznaka: "Trending",
    cijena: 15.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/Ha5e610efdf5c4557b781f3cf6dbc45f0o.jpg",
    video: "video/p18.mp4",
    poster: "img/poster-p18.jpg"
  },
  {
    id: 19,
    naziv: "Flying parachute toy",
    opis: "Throw it high and watch the little parachute float down. Simple outdoor fun that kids can play again and again. 🪂",
    oznaka: "Fan favourite",
    cijena: 7.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S5ec66e16bb9542d381bb91333c90f4177.jpg",
    video: "video/p19.mp4",
    poster: "img/poster-p19.jpg"
  },
  {
    id: 20,
    naziv: "Insect building blocks set",
    opis: "Build your own creepy-crawly insects from colourful blocks. A fun construction toy that sparks imagination. 🐞",
    oznaka: "Best gift",
    cijena: 9.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/Sbc08c598a0b24b4fac4922e2effb5bc5c.jpg",
    video: "video/p20.mp4",
    poster: "img/poster-p20.jpg"
  },
  {
    id: 21,
    naziv: "Wooden block puzzle game",
    opis: "A classic wooden puzzle where you fit the colourful blocks together. Great for training logic and spatial thinking. 🟦",
    oznaka: "Best gift",
    cijena: 14.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S7a81d02e769b41c589e6721d7c8b869bg.jpg",
    video: "video/p21.mp4",
    poster: "img/poster-p21.jpg"
  },
  {
    id: 22,
    naziv: "Finger biting dinosaur toy",
    opis: "Slip it on your finger and let the little dino chomp! A silly, funny toy that makes kids giggle. 🦖",
    oznaka: "TikTok hit",
    cijena: 9.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/S248b44c593d84c0ba8431b8f5c0ae681m.jpg",
    video: "video/p22.mp4",
    poster: "img/poster-p22.jpg"
  },
  {
    id: 23,
    naziv: "Cup stacking game",
    opis: "Stack and unstack colourful cups as fast as you can. A fast, fun game for one or more players that trains focus and speed. 🥤",
    oznaka: "Fan favourite",
    cijena: 11.90,
    slika: "https://ae-pic-a1.aliexpress-media.com/kf/Saee0064b9c0344efb7952710e6b2b5bfS.jpg",
    video: "video/p23.mp4",
    poster: "img/poster-p23.jpg"
  }
];

