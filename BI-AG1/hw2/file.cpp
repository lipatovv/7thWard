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
#include <stack>
#include <queue>
#include <random>
#include <type_traits>
#include <utility>

#endif



template < typename T >
class Queue 
{
  struct Node
  {
    T m_val;
    size_t uniqid;
    Node * left;
    Node * right;
    Node * parent;
    int height;
    int n_size;
    Node(T val)
    {
      m_val = std::move(val);
      left = nullptr;
      parent = nullptr;
      right = nullptr;
      height = 1;
      n_size = 1;    
    }
    Node()
    {
      left = nullptr;
      parent = nullptr;
      right = nullptr;
      height = 1;
      n_size = 1; 
    }
    ~Node() = default;
  };
  size_t a_size;
  Node * root;
  size_t uid;
  std::vector<Node * > my_map;
  void delHelper(Node * root)
  {
    if(!root)
        return;

    delHelper(root->left);
    delHelper(root->right);    
    delete root;
  }

  void del()
  {
    delHelper(root);
    a_size = 0;
    root = nullptr;
  }

  int find_size(Node *node) const
  {
    return node ? node->n_size : 0;
  }

  void update_size(Node *node) 
  {
    if (node) 
      node->n_size = 1 + find_size(node->right) + find_size(node->left);
  }

  int find_height(Node *node)
  {
    return node ? node->height : 0;
  }

  void update_height(Node *node) 
  {
    if (node) 
      node->height = 1 + std::max(find_height(node->right),find_height(node->left));
    
  }

  void left_rotate(Node ** A) 
  {
    Node * B = (*A)->right;
    Node * y = B->left;
    

    B->parent = (*A)->parent;

    B->left = (*A);
    (*A)->parent = B;

    (*A)->right = y;
    if(y)
      y->parent = (*A);

    update_height(*A);
    update_size(*A);
    (*A) = B;
    update_height(*A); 
    update_size(*A);
  } 

  void right_rotate(Node ** A) 
  {
    Node * B = (*A)->left;
    Node * y = B->right;
    
    B->parent = (*A)->parent;

    B->right = (*A);
    (*A)->parent = B;

    (*A)->left = y;
    if(y)
      y->parent = (*A);

    update_height(*A);
    update_size(*A);
    (*A) = B;
    update_height(*A);
    update_size(*A);
  }

  int control_balance(Node * node)
  {
    if(node == nullptr)
      return 0;
    return find_height(node->right) - find_height(node->left);
  }

  void rotate(Node ** current)
  {
    int bf = control_balance(*current);
    // std::cout << bf << std::endl; 

    if(bf > 1 && control_balance((*current)->right) >= 0 )
    {
      left_rotate(current);
    }
    else if(bf > 1 && control_balance((*current)->right) < 0)
    {
      right_rotate(&(*current)->right);
      left_rotate(current);
    }
    else if(bf < -1 && control_balance((*current)->left) <= 0)
    {
      right_rotate(current);
    }
    else if(bf < -1 && control_balance((*current)->left) > 0)
    {
      left_rotate(&(*current)->left);
      right_rotate(current);
    }
  }

  void help_insert(Node ** current, T & value , size_t index, size_t id)
  {
    if(*current == nullptr)
    {
      *current = new Node(std::move(value));
      my_map[id] = *current;
      (*current)->uniqid = id;
      a_size++;
      return;
    }
    // size_t res = UINT64_MAX; 
    size_t left_size = find_size((*current)->left);
    if( left_size < index)
    help_insert(&((*current)->right), value, index - left_size - 1, id);
    else if(left_size >= index)
    help_insert(&((*current)->left), value, index, id);

    

    if((*current)->left)
      (*current)->left->parent = *current;
    if((*current)->right)
      (*current)->right->parent = *current;

    update_height(*current);
    update_size(*current);
    rotate(current);
  }

  void showHelper(Node* node) const
  {
    if (node == nullptr)
        return;
        
    showHelper(node->left);
    std::cout << node->m_val << " ";
    showHelper(node->right);
  }
/////////////////////////////////

public:
  /////////////////////
  Queue():a_size(0), root(nullptr), uid(0)
  {
    my_map.reserve(1237);
  }
  ~Queue()
  {
    del();
  }
  
  const T& operator [] (size_t index) const
  {
    if(index < 0 || index >= size())
      throw std::out_of_range("");

    Node * current = root;
    while(current)
    {
      size_t left_size = find_size(current->left);
      if(left_size < index)
      {
        current = current->right;
        index -= left_size + 1;
      }
      else if(left_size > index)
        current = current->left;
      else
        break;
    }
    return current->m_val;
  }

  T& operator [] (size_t index)
  {
    if(index < 0 || index >= size())
      throw std::out_of_range("");

    Node * current = root;
    while(current)
    {
      size_t left_size = find_size(current->left);
      if(left_size < index)
      {
        current = current->right;
        index -= left_size + 1;
      }
      else if(left_size > index)
        current = current->left;
      else
        break;
    }
    return current->m_val;
  }

  void insert(size_t index, T value, size_t id)
  {
    if(index < 0 || index > size())
      throw std::out_of_range("");
    help_insert(&root, value, index, id);
  }

  void show() const
  {
    // std::cout << root->m_val <<  std::endl;
    showHelper(root);
    std::cout << std::endl;
  }

  T erase(size_t index)
  {
    T res;

    if(index < 0 || index >= size())
      throw std::out_of_range("");

    Node ** current = &root;
    std::stack<Node **> where_i_was;
    where_i_was.push(current);
    while(*current)
    {
      size_t left_size = find_size((*current)->left);
      if(left_size < index)
      {
        current = &((*current)->right);
        index -= left_size + 1;
      }
      else if(left_size > index)
        current = &((*current)->left);
      else
        break;
      
      where_i_was.push(current);
    }

    Node * tmp = *current;
    where_i_was.push(current);
    if(tmp->left && tmp->right)
    {
      current = &((*current)->left);
      where_i_was.push(current);
      while((*current)->right)
      {
        current = &((*current)->right);
        where_i_was.push(current);
      }
      std::swap((*current)->m_val, tmp->m_val);
      std::swap((*current)->uniqid, tmp->uniqid);
      my_map[tmp->uniqid] = tmp;
      
      
      tmp = *current;
    }
          
          
    Node* child = (tmp->left) ? tmp->left : tmp->right;
    if (child)
      child->parent = tmp->parent;
      
    *current = child;
    res = std::move(tmp->m_val);
    delete(tmp);
    a_size--;


    while (!where_i_was.empty())
    {
 
      Node ** tmp = where_i_was.top();
      where_i_was.pop();
      if((*tmp) == nullptr)
        continue;
      update_height(*tmp);
      update_size(*tmp);
      rotate(tmp);
    }
    
    return res;
  }

  bool empty() const
  {
    return (a_size == 0);
  }

  size_t size() const
  {
    return a_size;
  }
  
  struct Ref 
  {
    size_t m_id;
    Ref(size_t id):m_id(id){}
  };

  Ref push_last(T x)
  {
    my_map.push_back(nullptr);
    insert(size(), std::move(x), uid);
    return Ref(uid++);
  }
  
  T pop_first() // throw std::out_of_range if empty
  {
    if(empty())
      throw std::out_of_range("");
    return erase(0);
  } 

  size_t position(const Ref& it) const // new
  {
    Node * curr = my_map[it.m_id];
    size_t position = 0;
    position = find_size(curr->left);
    while(curr->parent)
    { 
      if(curr->parent->left == curr)
        curr = curr->parent;
      else if(curr->parent->right == curr)
      {
        curr = curr->parent;
        position += find_size(curr->left) + 1;
      }
    }
    return position;
  }

  void jump_ahead(const Ref& it, size_t jmp)
  {
    if(jmp == 0)
      return;
    size_t pos = position(it);
    if(jmp > pos)
      insert(0, erase(pos), it.m_id);
    else
      insert(pos - jmp, erase(pos), it.m_id);

    return;
  }
};

#ifndef __PROGTEST__

////////////////// Dark magic, ignore ////////////////////////

template < typename T >
auto quote(const T& t) { return t; }

std::string quote(const std::string& s) {
  std::string ret = "\"";
  for (char c : s) if (c != '\n') ret += c; else ret += "\\n";
  return ret + "\"";
}

#define STR_(a) #a
#define STR(a) STR_(a)

#define CHECK_(a, b, a_str, b_str) do { \
    auto _a = (a); \
    decltype(a) _b = (b); \
    if (_a != _b) { \
      std::cout << "Line " << __LINE__ << ": Assertion " \
        << a_str << " == " << b_str << " failed!" \
        << " (lhs: " << quote(_a) << ")" << std::endl; \
      fail++; \
    } else ok++; \
  } while (0)

#define CHECK(a, b) CHECK_(a, b, #a, #b)

#define CHECK_EX(expr, ex) do { \
    try { \
      (expr); \
      fail++; \
      std::cout << "Line " << __LINE__ << ": Expected " STR(expr) \
        " to throw " #ex " but no exception was raised." << std::endl; \
    } catch (const ex&) { ok++; \
    } catch (...) { \
      fail++; \
      std::cout << "Line " << __LINE__ << ": Expected " STR(expr) \
        " to throw " #ex " but got different exception." << std::endl; \
    } \
  } while (0)
 
////////////////// End of dark magic ////////////////////////


void test1(int& ok, int& fail) {
  Queue<int> Q;
  CHECK(Q.empty(), true);
  CHECK(Q.size(), 0);

  constexpr int RUN = 10, TOT = 105;

  for (int i = 0; i < TOT; i++) {
    Q.push_last(i % RUN);
    CHECK(Q.empty(), false);
    CHECK(Q.size(), i + 1);
  }

  for (int i = 0; i < TOT; i++) {
    CHECK(Q.pop_first(), i % RUN);
    CHECK(Q.size(), TOT - 1 - i);
  }

  CHECK(Q.empty(), true);
}

void test2(int& ok, int& fail) {
  Queue<int> Q;
  CHECK(Q.empty(), true);
  CHECK(Q.size(), 0);
  std::vector<decltype(Q.push_last(0))> refs;

  constexpr int RUN = 10, TOT = 105;

  for (int i = 0; i < TOT; i++) {
    refs.push_back(Q.push_last(i % RUN));
    CHECK(Q.size(), i + 1);
  }
  
  for (int i = 0; i < TOT; i++) CHECK(Q.position(refs[i]), i);
  
  Q.jump_ahead(refs[0], 15);
  Q.jump_ahead(refs[3], 0);
  
  CHECK(Q.size(), TOT);
  for (int i = 0; i < TOT; i++) CHECK(Q.position(refs[i]), i);

  Q.jump_ahead(refs[8], 100);
  Q.jump_ahead(refs[9], 100);
  Q.jump_ahead(refs[7], 1);

  static_assert(RUN == 10 && TOT >= 30);
  for (int i : { 9, 8, 0, 1, 2, 3, 4, 5, 7, 6 })
    CHECK(Q.pop_first(), i);

  for (int i = 0; i < TOT*2 / 3; i++) {
    CHECK(Q.pop_first(), i % RUN);
    CHECK(Q.size(), TOT - 11 - i);
  }

  CHECK(Q.empty(), false);
}

template < int TOT >
void test_speed(int& ok, int& fail) {
  Queue<int> Q;
  CHECK(Q.empty(), true);
  CHECK(Q.size(), 0);
  std::vector<decltype(Q.push_last(0))> refs;

  for (int i = 0; i < TOT; i++) {
    refs.push_back(Q.push_last(i));
    CHECK(Q.size(), i + 1);
  }
  
  for (int i = 0; i < TOT; i++) {
    CHECK(Q.position(refs[i]), i);
    Q.jump_ahead(refs[i], i);
  }

  for (int i = 0; i < TOT; i++) CHECK(Q.position(refs[i]), TOT - 1 - i);

  for (int i = 0; i < TOT; i++) {
    CHECK(Q.pop_first(), TOT - 1 - i);
    CHECK(Q.size(), TOT - 1 - i);
  }

  CHECK(Q.empty(), true);
}

int main() {
  int ok = 0, fail = 0;
  if (!fail) test1(ok, fail);
  if (!fail) test2(ok, fail);
  if (!fail) test_speed<1'000>(ok, fail);
 
  if (!fail) std::cout << "Passed all " << ok << " tests!" << std::endl;
  else std::cout << "Failed " << fail << " of " << (ok + fail) << " tests." << std::endl;
}

#endif


