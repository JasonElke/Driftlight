#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/godot.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <algorithm>
#include <vector>
using namespace godot;

struct Field { String kind; Vector2 center; float radius; Vector2 value; };
struct Disk { Vector2 center; float radius; };

class DriftPredictor : public RefCounted {
    GDCLASS(DriftPredictor,RefCounted)
protected:
    static void _bind_methods(){
        ClassDB::bind_method(D_METHOD("trace","origin","velocity","rocks","zones"), &DriftPredictor::trace);
    }
public:
    PackedVector2Array trace(Vector2 p,Vector2 v,Array rocks,Array zones) const {
        std::vector<Disk> disks;
        std::vector<Field> fields;
        for(int i=0;i<rocks.size();++i){
            Array r=rocks[i];
            disks.push_back({Vector2(r[0],r[1]),float(r[2])+16});
        }
        for(int i=0;i<zones.size();++i){
            Array z=zones[i];
            fields.push_back({z[0],Vector2(z[1],z[2]),float(z[3]),Vector2(z[4],z[5])});
        }
        constexpr float dt=1.f/120,drag=520;
        PackedVector2Array path;
        path.push_back(p);
        bool warped=false;
        for(int tick=0;tick<300 && v.length()>.001f;++tick){
            float speed=v.length();
            bool portal=false;
            for(auto &f:fields){
                auto delta=f.center-p;
                if(delta.length()>=f.radius) continue;
                if(f.kind=="portal"){
                    portal=true;
                    if(!warped) p=f.value;
                    break;
                }
                auto flow=f.kind=="jet"?f.value:delta.normalized().rotated(-.93f)*800;
                v=(v+flow*dt).normalized()*speed;
            }
            warped=portal;
            p+=v.normalized()*std::max(0.f,speed*dt-drag*dt*dt*.5f);
            // Mirror the hull across the four inner limits and tangent planes.
            auto wall=[](float &x,float &u,float lo,float hi){
                if(x<lo || x>hi){x=2*std::clamp(x,lo,hi)-x;u=-u;}
            };
            wall(p.x,v.x,72,1208);
            wall(p.y,v.y,148,622);
            for(auto &d:disks){
                auto offset=p-d.center;
                if(offset.length()<d.radius){
                    auto n=offset.normalized();
                    p+=n*(2*(d.radius-offset.length()));
                    if(v.dot(n)<0) v=v.bounce(n);
                }
            }
            v=v.move_toward(Vector2(),drag*dt);
            path.push_back(p);
        }
        return path;
    }
};
static void init(ModuleInitializationLevel level){
    if(level==MODULE_INITIALIZATION_LEVEL_SCENE) ClassDB::register_class<DriftPredictor>();
}
static void end_module(ModuleInitializationLevel){}
extern "C" GDExtensionBool GDE_EXPORT drift_init(GDExtensionInterfaceGetProcAddress get_proc,
    GDExtensionClassLibraryPtr library,GDExtensionInitialization *initialization){
    GDExtensionBinding::InitObject obj(get_proc,library,initialization);
    obj.register_initializer(init);
    obj.register_terminator(end_module);
    obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
    return obj.init();
}
