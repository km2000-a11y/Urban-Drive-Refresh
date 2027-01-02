import re, json, numpy as np, tscn
import os
REPO=os.environ.get('URBAN_DRIVE_ROOT', os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')))
CARS = {
"Schroder Compaque":("audi_s3_8l","1999 Audi S3"),
"Brutus Swinger":("pontiac_gto_2006","2006 Pontiac GTO"),
"Berkshire Blunt II":("jaguar_xfr_2010","2009 Jaguar XFR"),
"Colossus Titan Max":("hummer_h1","2000 Hummer H1"),
"Colossus Behemoth":("hummer_h2","2003 Hummer H2"),
"Mir Cars Nightwolf":("toyota_land_cruiser_80","1997 Toyota Land Cruiser 80 4.2 TD"),
"Brutus Viper":("shelby_gt500_1967","1967 Shelby GT500"),
"Mir Cars Hutch":("chevrolet_chevelle_ss","1970 Chevrolet Chevelle SS"),
"Schroder Comet":("porsche_911_targa_1997","1997 Porsche 911 Carrera Targa"),
"Schroder Atrix Q32":("audi_tt_roadster","2004 Audi TT Roadster"),
"Brutus Hustler":("lincoln_ls","2003 Lincoln LS"),
"Brutus Miami":("cadillac_seville_sts","2000 Cadillac Seville STS"),
"Kuro Vault":("lexus_ls400","1998 Lexus LS400"),
"Zenith Diplomat":("infiniti_q45t_1997","1997 Infiniti Q45t"),
"Strandberg Brick":("volvo_850r","1996 Volvo 850R"),
"Strandberg Turbo":("saab_95_aero_2003","2003 Saab 9-5 Aero"),
"Schroder 4Terrain":("vw_passat_tdi_2003","2003 VW Passat B5.5 2.5 TDI V6 180"),
"Brutus Haymaker":("chevrolet_silverado_ss_2003","2003 Chevrolet Silverado SS"),
"Sochaux Mistral":("peugeot_607","2005 Peugeot 607 2.7 HDi"),
"Zenith Centerback":("nissan_maxima_2002","2002 Nissan Maxima SE"),
"Zenith Horizon":("nissan_350z","2002 Nissan 350Z"),
"Kestrel Seabird":("lotus_exige_s","2005 Lotus Exige"),
"Kuro Serenity":("lexus_sc400","1999 Lexus SC400"),
"Kestrel Speedster":("morgan_aero_8","2001 Morgan Aero 8"),
"Berkshire Blunt":("jaguar_s_type_r","2004 Jaguar S-Type R"),
"Zenith Trumpet":("infiniti_g35_2006","2004 Infiniti G35"),
"Kronstadt Kompressor":("mercedes_c230_w202","1998 Mercedes C230 Kompressor"),
"Bartoli Cruiser":("maserati_4200_gt","2003 Maserati 4200"),
"Kestrel Battleaxe":("tvr_sagaris","2005 TVR Sagaris"),
"Schroder Smokescreen":("vw_golf_mk4","2002 VW Golf GT TDI"),
"Strandberg Artifact":("volvo_740_turbo","1986 Volvo 740 Turbo"),
"Brutus Eurocar":("ford_contour_svt","1995 Ford Contour SVT"),
"Berkshire Siamese":("jaguar_x_type","2002 Jaguar X-Type 3.0"),
"Brutus Matador":("ford_taurus_sho_1993","1993 Ford Taurus SHO"),
"Brutus Pillager":("ford_mustang_gt_2005","2005 Ford Mustang GT Convertible"),
"Brutus Haymaker Mini":("gmc_typhoon","1992 GMC Typhoon"),
"Brutus Monstertruck":("dodge_ram_srt10","2005 Dodge Ram SRT10 Quad Cab"),
"Brutus BR9":("lincoln_continental","1999 Lincoln Continental"),
"Bartoli Serpent":("alfa_romeo_gt","2006 Alfa Romeo GT 3.2"),
"Kronstadt Atrocity":("mercedes_e55_w210","2000 Mercedes E55 AMG"),
"Berkshire L6-S":("aston_martin_db7","1996 Aston Martin DB7"),
"Eisenach Batwing":("bmw_850ci","1994 BMW 850Ci"),
"Kronstadt President":("mercedes_cl600","2004 Mercedes CL600"),
"Schroder Predator":("porsche_911_turbo_996","2002 Porsche 911 Turbo (996)"),
"Eisenach Formula":("bmw_m5_e60","2007 BMW M5"),
"Kronstadt Trackster":("mercedes_sl65_black","2009 Mercedes SL65 AMG Black Series"),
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
