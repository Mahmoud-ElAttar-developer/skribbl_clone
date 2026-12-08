const getWord = () => {
  const adjectives = [
    "apple", "banana", "car", "dog", "elephant", "flower", "guitar",
    "house", "island", "jacket", "kite", "lion", "mountain", "notebook",
    "ocean", "piano", "queen", "robot", "sun", "tree", "umbrella",
    "violin", "whale", "xylophone", "yacht", "zebra"
  ];
  return adjectives[Math.floor(Math.random() * adjectives.length)];
};

module.exports = getWord;
