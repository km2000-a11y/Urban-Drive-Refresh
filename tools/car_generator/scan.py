import re, json, numpy as np, tscn
import os
REPO=os.environ.get('URBAN_DRIVE_ROOT', os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')))
CARS = {
"Colossus Titan Max":("hummer_h1","2000 Hummer H1"),
"Colossus Behemoth":("hummer_h2","2003 Hummer H2"),
"Schroder Nomad":("vw_touareg","2005 VW Touareg V10 TDI"),
"Mir Cars Nightwolf":("toyota_land_cruiser_80","1997 Toyota Land Cruiser 80 4.2 TD"),
"Brutus Widowmaker":("shelby_gt500_1967","1967 Shelby GT500"),
"Mir Cars Hutch":("chevrolet_chevelle_ss","1972 Chevelle SS"),
"Straeda Volant":("mini_cooper_s_cabrio","2012 Mini Cooper S Cabrio"),
"Eisenach Bengal":("bmw_130i","2007 BMW 130i"),
"Schroder Atrix Q32":("audi_tt_roadster","2004 Audi TT Roadster"),
"Berkshire Siamese":("jaguar_x_type","2003 Jaguar X-Type Estate 3.0"),
"Mir Cars Goblin":("lincoln_ls","2003 Lincoln LS"),
"Brutus Miami":("cadillac_seville_sts","2002 Cadillac Seville STS"),
"Kuro Vault":("lexus_ls400","1998 Lexus LS400"),
"Zenith Diplomat":("infiniti_q45t_1997","1997 Infiniti Q45t"),
"Berkshire Mocha":("jaguar_xj8_2006","2005 Jaguar XJ6 2.7 Diesel"),
"Brutus Mammoth":("chevrolet_trailblazer_ss","2007 Chevrolet Trailblazer SS"),
"Strandberg Predator":("volvo_850r","1996 Volvo 850R"),
"Zenith Stingray":("nissan_maxima_2002","2002 Nissan Maxima SE"),
"Kronstadt Atrocity":("mercedes_ml55","2001 Mercedes-Benz ML55 AMG"),
"Schroder Prince":("vw_passat_w8","2002 VW Passat W8"),
"Zenith Horizon":("nissan_350z","2003 Nissan 350Z"),
"Schroder Habanero":("porsche_cayenne_s","2009 Porsche Cayenne 3.0 Diesel"),
"Kestrel Seabird":("lotus_exige_s","2005 Lotus Exige"),
"Kuro Serenity":("lexus_sc400","1999 Lexus SC400"),
"Kestrel Speedster":("morgan_aero_8","2001 Morgan Aero 8"),
"Berkshire Blunt":("jaguar_s_type_r","2004 Jaguar S-Type R"),
"Berkshire V12-S":("aston_martin_db9","2004 Aston DB9"),
"Berkshire Mark E":("jaguar_xkr_2008","2008 Jaguar XKR"),
"Berkshire Burmese":("jaguar_xj_2010","2010 Jaguar XJ 5.0"),
"Kuro Workhorse":("toyota_tacoma_2006","2006 Toyota Tacoma Double Cab supercharged"),
"Brutus Bodybuilder":("buick_regal_gs_2003","2003 Buick Regal GS"),
"Zenith Centerback":("infiniti_g35_2006","2006 Infiniti G35"),
"Berkshire Carbon":("jaguar_xf_27d","2009 Jaguar XF 2.7d"),
"Kronstadt Kompressor":("mercedes_c230_w202","1997 Mercedes C230 Kompressor"),
"Brutus Captain":("lincoln_aviator","2004 Lincoln Aviator"),
"Eisenach Formula":("bmw_m5_e60","2006 BMW M5"),
"Bartoli Cruiser":("maserati_4200_gt","2003 Maserati 4200"),
"Bartoli Serpent":("alfa_romeo_gt","2006 Alfa Romeo GT 3.2"),
"Berkshire Tempest":("aston_martin_vanquish","2002 Aston Vanquish"),
"Brutus Venom":("chevrolet_corvette_z06","2005 Corvette C6"),
"Kestrel Battleaxe":("tvr_sagaris","2005 TVR Sagaris"),
"Linetti Shepherd":("lamborghini_gallardo","2004 Gallardo"),
"Linetti Firestorm":("lamborghini_diablo_roadster","1997 Diablo Roadster"),
"Linetti Terror":("lamborghini_murcielago","2001 Murcielago"),
"Mir Cars Raptor":("saleen_s7","2004 Saleen S7"),
"Kestrel Guillotine":("tvr_tuscan","2002 TVR Tuscan"),
"Brutus Thunderbolt":("shelby_cobra_concept","2004 Shelby Cobra Concept"),
"Mir Cars Athletic C70":("pagani_zonda_c12s","2002 Pagani Zonda C12S"),
"Bartoli Track Cruiser":("maserati_mc12","2005 Maserati MC12"),
}
def nums(s): return [float(x) for x in re.findall(r'-?[\d.]+(?:e[-+]?\d+)?', s[s.find('(')+1:] if '(' in s else s)]
def xform(v):
    if v is None: return np.eye(4)
    n=nums(v); M=np.eye(4)
    M[:3,:3]=np.array(n[:9]).reshape(3,3)  # row-major rows
    M[:3,3]=n[9:12]; return M
# Godot Transform3D(xx, xy, xz, yx, yy, yz, zx, zy, zz, ox, oy, oz): basis rows? In Godot 4 text: Basis(x_axis..)?? handled by check below
def load(name):
    t=open(f'{REPO}/Cars/{name}.tscn').read()
    return t, tscn.parse(t)
def nodes(secs):
    out=[]
    for s in secs:
        if s['kind']!='node': continue
        nm=tscn.hattr(s['hdr'],'name'); par=tscn.hattr(s['hdr'],'parent'); typ=tscn.hattr(s['hdr'],'type')
        path = nm if par is None else (nm if par=='.' else par+'/'+nm)
        out.append(dict(name=nm,parent=par,type=typ,path=path,props=dict(s['props']),sec=s))
    return out
def subres(secs):
    d={}
    for s in secs:
        if s['kind']=='sub_resource':
            d[tscn.hattr(s['hdr'],'id')]=dict(type=tscn.hattr(s['hdr'],'type'),props=dict(s['props']))
    return d
def ext(secs):
    d={}
    for s in secs:
        if s['kind']=='ext_resource':
            d[tscn.hattr(s['hdr'],'id')]=dict(type=tscn.hattr(s['hdr'],'type'),path=tscn.hattr(s['hdr'],'path'))
    return d
def mesh_aabb(sr):
    p=sr['props']; t=sr['type']
    if t in('BoxMesh','PrismMesh'):
        sz=nums(p.get('size','Vector3(1,1,1)')) if 'size' in p else [1,1,1]
        if t=='PrismMesh' and 'size' not in p: sz=[1,1,1]
        return np.array(sz)
    if t=='CylinderMesh':
        r=max(float(p.get('top_radius',0.5)),float(p.get('bottom_radius',0.5))); h=float(p.get('height',2))
        return np.array([2*r,h,2*r])
    if t=='SphereMesh':
        r=float(p.get('radius',0.5)); h=float(p.get('height',1)); return np.array([2*r,h,2*r])
    if t=='CapsuleMesh':
        r=float(p.get('radius',0.5)); h=float(p.get('height',2)); return np.array([2*r,h,2*r])
    return None
def world(nlist, path):
    byp={n['path']:n for n in nlist}
    M=np.eye(4); parts=path.split('/')
    for i in range(len(parts)):
        n=byp['/'.join(parts[:i+1])]; M=M@xform(n['props'].get('transform'))
    return M
