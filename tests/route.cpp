// Find conservative no-bounce routes through ordered pearls on a visibility graph.
#include <algorithm>
#include <cmath>
#include <iostream>
#include <vector>
#include <queue>
#include <utility>
using namespace std;
struct Point {
    double x,y;
    Point operator-(Point b) const {return {x-b.x,y-b.y};}
    double dot(Point b) const {return x*b.x+y*b.y;}
    double norm() const {return hypot(x,y);}
};
struct Disk {Point center; double radius;};
int main(){
    int targets, hazards, limit;
    while(cin>>targets>>hazards>>limit){
        vector<Point> p(targets);
        for(auto& v:p) cin>>v.x>>v.y;
        vector<Disk> disks(hazards);
        for(auto& d:disks) cin>>d.center.x>>d.center.y>>d.radius;
        for(int x=95;x<1200;x+=36)
            for(int y=165;y<620;y+=36) p.push_back({double(x),double(y)});
        auto clear=[&](Point a,Point b){
            Point delta=b-a;
            if(delta.norm()>770 || delta.norm()<3) return false;
            for(auto d:disks){
                Point u=d.center-a;
                double f=clamp(u.dot(delta)/delta.dot(delta),0.,1.);
                if(hypot(u.x-f*delta.x,u.y-f*delta.y)<d.radius+6) return false;
            }
            return true;
        };
        vector<int> route;
        for(int k=1;k<targets;k++){
            vector<int> parent(p.size(),-1);
            queue<int> q;
            q.push(k-1);
            parent[k-1]=k-1;
            while(!q.empty() && parent[k]<0){
                int v=q.front(); q.pop();
                for(int j=k;j<int(p.size());j++)
                    if(parent[j]<0 && clear(p[v],p[j])){
                        parent[j]=v;
                        q.push(j);
                    }
            }
            if(parent[k]<0) return 2;
            vector<int> part;
            for(int j=k;j!=k-1;j=parent[j]) part.push_back(j);
            route.insert(route.end(),part.rbegin(),part.rend());
        }
        cerr<<route.size()<<" / "<<limit<<" boosts\n";
        for(int j:route) cout<<p[j].x<<" "<<p[j].y<<" ";
        cout<<"\n";
    }
}
