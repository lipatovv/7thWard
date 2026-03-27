#ifndef __PROGTEST__
#include <cassert>
#include <iomanip>
#include <cstdint>
#include <iostream>
#include <memory>
#include <limits>
#include <optional>
#include <algorithm>
#include <bitset>
#include <list>
#include <array>
#include <vector>
#include <deque>
#include <unordered_set>
#include <unordered_map>
#include <set>
#include <map>
#include <stack>
#include <queue>
#include <random>
#include <type_traits>
#include <compare>

enum struct Direction {
  UP, DOWN, LEFT, RIGHT
};

struct Position {
  size_t row = -1, col = -1;

  constexpr Position() = default;
  constexpr Position(size_t r, size_t c) : row(r), col(c) {}

  Position move(Direction d) const {
    using enum Direction;
    switch (d) {
      case UP:    return { row - 1, col };
      case DOWN:  return { row + 1, col };
      case LEFT:  return { row, col - 1 };
      case RIGHT: return { row, col + 1 };
    }
    assert(0);
  }

  friend constexpr auto operator <=> (Position, Position) = default;
};

enum struct Tile : uint8_t {
  WALL, EMPTY, TRAP
};

struct Map {
  static inline constexpr Position INVALID_POS = { -size_t(1), -size_t(1) };

  std::vector<std::vector<Tile>> tiles;
  Position hero = INVALID_POS, beast = INVALID_POS;
  Position exit = INVALID_POS;


  Map() = default;
  Map(std::string_view s) {
    tiles.emplace_back();

    auto set_pos = [&](Position& p, const char *err_msg) {
      if (p != INVALID_POS) throw std::invalid_argument(err_msg);
      p = { tiles.size() - 1, tiles.back().size() };
      tiles.back().push_back(Tile::EMPTY);
    };

    for (char c : s) switch (c) {
      case 'H': set_pos(hero, "Multiple heroes");
        break;
      case 'B': set_pos(beast, "Multiple beasts");
        break;
      case 'E': set_pos(exit, "Multiple exits");
        break;
      case ' ': tiles.back().push_back(Tile::EMPTY);
        break;
      case 'W': tiles.back().push_back(Tile::WALL);
        break;
      case 'T': tiles.back().push_back(Tile::TRAP);
        break;
      case '\n': tiles.emplace_back();
        break;
      default:
        throw std::invalid_argument("Unknown tile");
    }

    if (hero == INVALID_POS) throw std::invalid_argument("No hero");
    if (beast == INVALID_POS) throw std::invalid_argument("No beast");
    if (exit == INVALID_POS) throw std::invalid_argument("No exit");

    for (const auto& row : tiles)
      if (row.size() != tiles[0].size())
        throw std::invalid_argument("Non-rectangular maze");
  }

  // Get tile at given position, WALL if the position is out of map
  Tile operator [] (Position p) const {
    if (p.row >= tiles.size()) return Tile::WALL;
    const auto& row = tiles[p.row];
    return p.col < row.size() ? row[p.col] : Tile::WALL;
  }
};

using Path = std::vector<Position>;

#endif

class Vertex
{
public:
  Position p_hero;
  Position p_monster;
  Vertex(Position hero, Position monster ):p_hero(hero), p_monster(monster){}
  ~Vertex() = default;
  Vertex() : p_hero(Position(-1, -1)), p_monster(Position(-1, -1)) {}
  bool operator==(const Vertex& other) const {
    return p_hero == other.p_hero && p_monster == other.p_hero;
  }

  friend auto operator <=> (const Vertex & a, const Vertex & b) = default;
};

bool isValidMove(Position & hero, size_t rows, size_t col, const Map& map)
{
  return hero.row >= 0 && hero.row < rows && hero.col >= 0 
  && hero.col < col && (map.tiles[hero.row][hero.col] == Tile::EMPTY);
}

// Beast is always a struct with a method `move`
// with the same signature as in SampleBeast
template < typename Beast >
Path find_escape_route(const Map& map, const Beast& beast) 
{
  std::vector<Position> path;
  std::set<Vertex> visited;
  std::map<Vertex, Vertex> predecessors;
  std::queue<Vertex> queue_of_vertex;

  size_t rows = map.tiles.size();
  size_t cols = map.tiles[0].size();
  

  Vertex konec(Position(-1, -1), Position(-1, -1));
  Vertex start(map.hero, map.beast);

  queue_of_vertex.push(start);
  visited.insert(start);
  predecessors[start] = konec;

  while (!queue_of_vertex.empty())
  {
    Vertex curr = queue_of_vertex.front();
    queue_of_vertex.pop();

    if (curr.p_hero == map.exit) 
    {
      for (Vertex step = curr; step != konec; step = predecessors[step]) 
      {
        path.emplace_back(step.p_hero);
      }
      reverse(path.begin(), path.end());
      return path;
    }

    for (auto  dir : {Direction::UP, Direction::DOWN, Direction::LEFT, Direction::RIGHT})
    {
      Position newpos_h = curr.p_hero.move(dir);
      Position newpos_b = beast.move(map, newpos_h, curr.p_monster);
      Vertex new_vertex(newpos_h, newpos_b);

      if (isValidMove(newpos_h, rows, cols, map) && (newpos_h != newpos_b) && !visited.contains(new_vertex))
      {
        visited.insert(new_vertex);
        predecessors[new_vertex] = curr;
        queue_of_vertex.push(new_vertex);
      }
    }
  }
  return path;
}

#ifndef __PROGTEST__


// Sample beast which does two moves per one hero move and it might be
// allowed to step on traps
struct SampleBeast {
  SampleBeast(bool can_step_on_trap) : can_step_on_trap(can_step_on_trap) {}

  Position move(const Map& map, Position hero, Position beast) const {
    return one_move(map, hero, one_move(map, hero, beast));
  }

  private:
  Position one_move(const Map& map, Position hero, Position beast) const 
  {
    using enum Direction;

    if (beast.row != hero.row) {
      Position target = beast.move(beast.row > hero.row ? UP : DOWN);
      if (can_move_to(map, target)) return target;
    }

    if (beast.col != hero.col) {
      Position target = beast.move(beast.col > hero.col ? LEFT : RIGHT);
      if (can_move_to(map, target)) return target;
    }

    return beast;
  }

  bool can_move_to(const Map& map, Position p) const {
    switch (map[p]) {
      case Tile::EMPTY: return true;
      case Tile::TRAP: return can_step_on_trap;
      default: return false;
    }
  }

  bool can_step_on_trap;
};

// solutions for SampleBeast<true> and SampleBeast<false>
const std::tuple<size_t, size_t, Map> TESTS[] = {
  {  7,  7, Map{"E     H              B"}},
  {  0,  0, Map{"E            H       B"}},
  { 14, 14, Map{"E            H   W   B"}},
  {  0,  0, Map{"E  W  H              B"}},
  {  0,  0, Map{"            H       BE"}},
  {  0,  0, Map{"E  T  H              B"}},
  {  7,  7, Map{"E     H        T     B"}},

  { 10, 10, Map{"E        H  W   W   WB\n"
                "              W   W   "}},

  { 10, 10, Map{"E   W  H    W   W   WB\n"
                "              W   W   "}},


  {  0, 26, Map{"W   W   T   T   T   WB\n"
                "E W   W   W   W  H    "}},

  { 16, 16, Map{"W   W   W H W   W   WB\n"
                "E W   W   W   W   W   "}},

  {  0, 27, Map{"E                     \n"
                "   WWWWWWWWWTWWWWWW   \n"
                "   W  B         H W   \n"
                "                      "}},

  { 36, 36, Map{"E                     \n"
                "  WWWWWWWWWWWWWWW W   \n"
                "            W   WHW B \n"
                "            W W W W   \n"
                "            W W W W   \n"
                "            W W W W   \n"
                "              W   W   "}},

  {  0, 33, Map{"E                                 B\n"
                "                                   \n"
                "                                   \n"
                "                                   \n"
                "                         T         \n"
                "                           H       \n"
                "                                   "}},

  { 35, 35, Map{"E                                 B\n"
                "                                   \n"
                "                                   \n"
                "                                   \n"
                "                         W         \n"
                "                         W H       \n"
                "                                   "}},
};

template < typename Beast >
bool test_map(size_t ref, const Map& map, const Beast& beast) {
  auto sol = find_escape_route(map, beast);
  return sol.size() == ref;
}

int main() {
  int ok = 0, fail = 0;

  for (auto&& [ ref_t, ref_f, map ] : TESTS) {
    (test_map(ref_t, map, SampleBeast{true}) ? ok : fail)++;
    (test_map(ref_f, map, SampleBeast{false}) ? ok : fail)++;
  }
 
  if (fail == 0) std::cout << "Passed all " << ok << " tests!" << std::endl;
  else std::cout << fail << " of " << ok + fail << " tests failed" << std::endl;
  return 0;
}

#endif


