// C-- demo: tridy, pole, metody, if/while s jednoduchymi podminkami
class Point
{
   int x;
   int y;
   int sum ()
   {
      return x;
   }
} ;

class Shape
{
   Point * origin;
   int width;
   int height;
   int area ()
   {
      return width;
   }
} ;

int main ()
{
   Point * p;
   int n = 3;
   int m;
   m = n;
   p = n;
   if (n)
   {
      m = n;
   }
   else
   {
      m = m;
   }
   while (n)
   {
      m = n;
   }
}
