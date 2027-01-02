import re, json, numpy as np, tscn
import os
REPO=os.environ.get('URBAN_DRIVE_ROOT', os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')))
CARS = {
"Berkshire Classico":("jaguar_e_type_v12","1973 Jaguar E-Type V12"),
"Schroder Compaque":("audi_s3_8l","1999 Audi S3"),
"Mir Cars Sunstrike":("pontiac_gto_2006","2006 Pontiac GTO"),
"Berkshire Blunt II":("jaguar_xfr_2010","2009 Jaguar XFR"),
"Brutus Swinger":("chevrolet_camaro_z28","2001 Chevrolet Camaro Z28"),
"Kronstadt Suits":("mercedes_e55_w211","2006 Mercedes E55 AMG"),
"Kronstadt LeMans":("mercedes_clk_gtr","1997 Mercedes CLK GTR"),
"Colossus Titan Max":("hummer_h1","2000 Hummer H1"),
"Colossus Behemoth":("hummer_h2","2003 Hummer H2"),
"Schroder Adventurer":("vw_touareg","2002 VW Touareg V10 TDI"),
"Mir Cars Nightwolf":("toyota_land_cruiser_80","1997 Toyota Land Cruiser 80 4.2 TD"),
"Brutus Widowmaker":("shelby_gt500_1967","1967 Shelby GT500"),
"Mir Cars Hutch":("chevrolet_chevelle_ss","1970 Chevrolet Chevelle SS"),
"Schroder Comet":("porsche_911_targa_1997","1997 Porsche 911 Carrera Targa"),
"Schroder Atrix Q32":("audi_tt_roadster","2004 Audi TT Roadster"),
"Brutus Hustler":("lincoln_ls","2003 Lincoln LS"),
"Brutus Miami":("cadillac_seville_sts","2000 Cadillac Seville STS"),
"Kuro Vault":("lexus_ls400","1998 Lexus LS400"),
"Zenith Diplomat":("infiniti_q45t_1997","1997 Infiniti Q45t"),
"Strandberg Brick":("volvo_850r","1996 Volvo 850R"),
"Strandberg Aero":("saab_95_aero_2003","2003 Saab 9-5 Aero"),
"Schroder 4Terrain":("vw_passat_tdi_2003","2003 VW Passat B5.5 2.5 TDI V6 180"),
"Brutus Coupe":("ford_mustang_gt_2003","2003 Ford Mustang GT"),
"Brutus Haymaker":("chevrolet_silverado_ss_2003","2003 Chevrolet Silverado SS"),
"Sochaux Mistral":("peugeot_607","2005 Peugeot 607 2.7 HDi"),
"Zenith Centerback":("nissan_maxima_2002","2002 Nissan Maxima SE"),
"Zenith Horizon":("nissan_350z","2002 Nissan 350Z"),
"Kestrel Seabird":("lotus_exige_s","2005 Lotus Exige"),
"Kuro Serenity":("lexus_sc400","1999 Lexus SC400"),
"Kestrel Speedster":("morgan_aero_8","2001 Morgan Aero 8"),
"Berkshire Blunt":("jaguar_s_type_r","2004 Jaguar S-Type R"),
"Berkshire L6-S":("aston_martin_db9","1996 Aston Martin DB7 (DB9 body)"),
"Zenith Trumpet":("infiniti_g35_2006","2004 Infiniti G35"),
"Kronstadt Kompressor":("mercedes_c230_w202","1998 Mercedes C230 Kompressor"),
"Bartoli Cruiser":("maserati_4200_gt","2003 Maserati 4200"),
"Brutus R-1Z":("chevrolet_corvette_z06","2009 Chevrolet Corvette ZR1 (C6 body)"),
"Kestrel Battleaxe":("tvr_sagaris","2005 TVR Sagaris"),
"Linetti Shepherd":("lamborghini_gallardo","2005 Gallardo"),
"Linetti Firestorm":("lamborghini_diablo_roadster","1997 Diablo Roadster"),
"Mir Cars Raptor":("saleen_s7","2000 Saleen S7"),
"Mir Cars Athletic C70":("pagani_zonda_c12s","2003 Pagani Zonda C12S"),
"Bartoli Track Cruiser":("maserati_mc12","2004 Maserati MC12"),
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
