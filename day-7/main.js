const fs = require('fs');
const readline = require('readline');

async function main() {
  let locations = await loadLocations();

  const knownLocations = new Map();

  while (knownLocations.get('SHOVEL') === undefined) {
    locations = traceLocations(locations, knownLocations);
  }
  console.log(knownLocations.get('SHOVEL'));
}

// idgaf this language is ass so this implementation will be ass too
function parseLine(line) {
  const tokens = line.split(' ');
  if (tokens.length === 6) {
    return { tag: 'between', location: tokens[0], first: tokens[3], second: tokens[5] }
  } else if (tokens.length === 5) {
    const [dx, dy] = tokens[2].split(',');
    return { tag: 'from', location: tokens[0], dx: Number(dx), dy: Number(dy), other: tokens[4] }
  } else if (tokens.length === 4) {
    const [x, y] = tokens[3].split(',');
    return { tag: 'at', location: tokens[0], x: Number(x), y: Number(y) }
  }
}

async function loadLocations() {
  const fileStream = fs.createReadStream('data.txt');

  const rl = readline.createInterface({
    input: fileStream,
    crlfDelay: Infinity
  });

  const result = [];

  for await (const line of rl) {
    result.push(parseLine(line));
  }

  return result;
}

function dependencies(location) {
  switch (location.tag) {
    case 'at':
      return [];
    case 'between':
      return [location.first, location.second]
    case 'from':
      return [location.other]
  }
}

function traceLocations(locations, knownLocations) {
  const remaining = [];
  for (const location of locations) {
    if (dependencies(location).every(loc => knownLocations.has(loc))) {
      switch (location.tag) {
        case 'at':
          knownLocations.set(location.location, [location.x, location.y]);
          break;
        case 'between':
          knownLocations.set(location.location, [
            (knownLocations.get(location.first)[0] + knownLocations.get(location.second)[0]) / 2,
            (knownLocations.get(location.first)[1] + knownLocations.get(location.second)[1]) / 2,
          ]);
          break;
        case 'from':
          knownLocations.set(location.location, [
            knownLocations.get(location.other)[0] + location.dx,
            knownLocations.get(location.other)[1] + location.dy,
          ]);
      }
    } else {
      remaining.push(location);
    }
  }
  return remaining;
}

main();