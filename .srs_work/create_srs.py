from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from PIL import Image, ImageDraw, ImageFont
import os, re, glob, math

ROOT=r'C:\opticart_admin'; W=os.path.join(ROOT,'.srs_work')
OUT=os.path.join(ROOT,'Opti_Cart_and_Opticart_Admin_SRS_Updated.docx')
ADMIN=os.path.join(W,'admin_images','OPTICART_ADMIN_IMAGES')
BUYER=os.path.join(W,'buyer_images','OPTI_CART IMAGES')
DG=os.path.join(W,'diagrams');os.makedirs(DG,exist_ok=True)
d=Document(r'C:\Users\Alpesh\Desktop\project-format.docx')

def setp(p,s):
    if p.runs:
        p.runs[0].text=s
        for r in p.runs[1:]:r.text=''
    else:p.add_run(s)
for p in d.paragraphs:
    if p.text.strip()=='[Project Name]':setp(p,'OPTI CART AND OPTICART ADMIN')
    if p.text.strip()=='A PROJECTREPORT':setp(p,'A PROJECT REPORT AND SOFTWARE REQUIREMENTS SPECIFICATION')
br=next((p for p in d.paragraphs if p._p.pPr is not None and p._p.pPr.sectPr is not None and p._p.getprevious() is not None and 'Place:' in ''.join(x.text or '' for x in p._p.getprevious().xpath('.//w:t'))),None)
if br is None:raise RuntimeError('Could not locate section break after the declaration')
def before(anchor,text,style='Body Text',page=False):
    p=anchor.insert_paragraph_before(text,style=style)
    if page:p.paragraph_format.page_break_before=True
    return p
ack=before(br,'ACKNOWLEDGEMENT','Heading 1',True)
before(br,'We acknowledge the academic guidance and support provided by the School of Engineering at RK University during preparation of this project report. We also thank the contributors who developed and reviewed the Opti Cart buyer application and the Opticart Admin seller application. This specification was prepared from the supplied source code, Firebase configuration, project-format document, and application screenshots.','Body Text')
ab=before(br,'ABSTRACT','Heading 1',True)
before(br,'Opti Cart is a two-application e-commerce system. The opti_cart buyer application supports customer accounts, product discovery, product details, wishlists, cart management, checkout, order history, addresses, profile settings, and support. The separate opticart_admin application lets authenticated sellers publish products, view store summaries, review incoming orders, advance fulfillment, and see customer summaries. Both apps connect to Firebase project opti-cart-e3194. Shared product records are stored in Firestore; product photos are uploaded to Cloudinary and represented by URLs in Firestore. Buyer checkout writes a buyer order-history record and seller-scoped records for products from the live catalog. Built-in demonstration products remain in the buyer app alongside live products. The supplied UPI-styled checkout is a local demonstration rather than a production payment gateway. The uploaded buyer order shape, admin stock reconciler, and supplied rules do not agree on stock-adjustment fields; reliable inventory synchronization therefore remains an integration requirement, not a verified behavior.','Body Text')

# Keep the cover/declaration and their section break; remove the template's stale TOC/model tables.
body=d.element.body;n=br._p.getnext()
while n is not None and n.tag!=qn('w:sectPr'):
    nxt=n.getnext();body.remove(n);n=nxt
sec=d.sections[-1]
sec.page_width=Inches(8.27);sec.page_height=Inches(11.69)
sec.left_margin=sec.right_margin=sec.top_margin=sec.bottom_margin=Inches(1)
sec.header_distance=sec.footer_distance=Inches(.49)

def bookmark(p,name,bid):
    a=OxmlElement('w:bookmarkStart');a.set(qn('w:id'),str(bid));a.set(qn('w:name'),name)
    z=OxmlElement('w:bookmarkEnd');z.set(qn('w:id'),str(bid))
    p._p.insert(0,a);p._p.append(z)
def field(run,code,value='1'):
    a=OxmlElement('w:fldChar');a.set(qn('w:fldCharType'),'begin');a.set(qn('w:dirty'),'true')
    b=OxmlElement('w:instrText');b.set(qn('xml:space'),'preserve');b.text=' '+code+' '
    c=OxmlElement('w:fldChar');c.set(qn('w:fldCharType'),'separate')
    t=OxmlElement('w:t');t.text=value
    e=OxmlElement('w:fldChar');e.set(qn('w:fldCharType'),'end')
    run._r.extend([a,b,c,t,e])
toc=[]
bookmark(ack,'_TocAck',500);bookmark(ab,'_TocAbstract',501)
toc += [(1,'ACKNOWLEDGEMENT','_TocAck',500),(1,'ABSTRACT','_TocAbstract',501)]
th=d.add_paragraph('TABLE OF CONTENTS',style='Heading 1');th.paragraph_format.page_break_before=True
tt=d.add_table(rows=1,cols=2);tt.alignment=WD_TABLE_ALIGNMENT.CENTER;tt.autofit=False
tt.columns[0].width=Inches(5.45);tt.columns[1].width=Inches(.8)
for i,label in enumerate(['TITLE','PAGE NO.']):
    c=tt.rows[0].cells[i];c.text=label;c.width=Inches(5.45 if i==0 else .8)
    sh=OxmlElement('w:shd');sh.set(qn('w:fill'),'1F3D35');c._tc.get_or_add_tcPr().append(sh)
    p=c.paragraphs[0];p.alignment=WD_ALIGN_PARAGRAPH.CENTER if i else WD_ALIGN_PARAGRAPH.LEFT
    for r in p.runs:r.bold=True;r.font.name='Times New Roman';r.font.size=Pt(10);r.font.color.rgb=RGBColor(255,255,255)
rep=OxmlElement('w:tblHeader');rep.set(qn('w:val'),'true');tt.rows[0]._tr.get_or_add_trPr().append(rep)
d.add_paragraph().add_run().add_break(WD_BREAK.PAGE)

bid=1
def h(text,level=1,in_toc=True):
    global bid
    p=d.add_paragraph(text,style=f'Heading {level}');p.paragraph_format.keep_with_next=True
    if level==1:p.paragraph_format.page_break_before=True
    nm=f'_TocOpti{bid:04d}';bookmark(p,nm,bid)
    if in_toc:toc.append((level,text,nm,bid))
    bid+=1
    return p
def para(text,style='Body Text'):
    p=d.add_paragraph(style=style);p.paragraph_format.alignment=WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.space_after=Pt(6);p.add_run(text);return p
def bullet(text):
    p=d.add_paragraph(style='Body Text');p.paragraph_format.space_after=Pt(3);p.paragraph_format.left_indent=Inches(.22);p.paragraph_format.first_line_indent=Inches(-.18);p.add_run('– '+text)
def shade(c,color):
    s=OxmlElement('w:shd');s.set(qn('w:fill'),color);c._tc.get_or_add_tcPr().append(s)
def celltext(c,text,bold=False,color=None,size=9,align=None):
    c.text='';p=c.paragraphs[0];p.paragraph_format.space_after=Pt(2);p.paragraph_format.space_before=Pt(2)
    if align is not None:p.alignment=align
    r=p.add_run(str(text));r.font.name='Times New Roman';r.font.size=Pt(size);r.bold=bold
    if color:r.font.color.rgb=RGBColor(*color)
    c.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER
def table(headers,rows,widths=None,fs=9):
    t=d.add_table(rows=1,cols=len(headers));t.style='Normal Table';t.alignment=WD_TABLE_ALIGNMENT.CENTER;t.autofit=False
    borders=OxmlElement('w:tblBorders')
    for edge in ('top','left','bottom','right','insideH','insideV'):
        e=OxmlElement(f'w:{edge}');e.set(qn('w:val'),'single');e.set(qn('w:sz'),'4');e.set(qn('w:color'),'D9E1DD');borders.append(e)
    t._tbl.tblPr.append(borders)
    if widths:
        for col,w in zip(t.columns,widths):col.width=Inches(w)
    for i,x in enumerate(headers):
        c=t.rows[0].cells[i];celltext(c,x,True,(255,255,255),fs);shade(c,'1F3D35')
        if widths:c.width=Inches(widths[i])
    mark=OxmlElement('w:tblHeader');mark.set(qn('w:val'),'true');t.rows[0]._tr.get_or_add_trPr().append(mark)
    for ri,row in enumerate(rows):
        cs=t.add_row().cells
        for ci,x in enumerate(row):
            celltext(cs[ci],x,size=fs)
            if widths:cs[ci].width=Inches(widths[ci])
            if ri%2:shade(cs[ci],'F2F5F3')
    d.add_paragraph().paragraph_format.space_after=Pt(2)
    return t

# Embedded diagrams use simple, readable vector-like boxes and arrows.
regular=r'C:\Windows\Fonts\arial.ttf';bold=r'C:\Windows\Fonts\arialbd.ttf'
def font(s,b=False):
    try:return ImageFont.truetype(bold if b else regular,s)
    except:return ImageFont.load_default()
def diagram(name,title,boxes,links,size=(1500,760)):
    im=Image.new('RGB',size,'white');dr=ImageDraw.Draw(im);dr.text((size[0]//2,24),title,font=font(32,True),fill='#19392f',anchor='ma');pos={}
    fills={'actor':'#E8F1ED','store':'#EAF0FA','external':'#FFF4DD','process':'#DDF3EA'}
    for key,x,y,w,hh,lines,kind in boxes:
        pos[key]=(x,y,w,hh);dr.rounded_rectangle((x,y,x+w,y+hh),radius=22,fill=fills[kind],outline='#16775F',width=4)
        yy=y+(hh-len(lines)*36)//2
        for line in lines:dr.text((x+w//2,yy),line,font=font(23,True),fill='#18352d',anchor='mm');yy+=36
    for a,b,label in links:
        x,y,w,hh=pos[a];xx,yy,ww,hhh=pos[b];sx=x+w if xx>=x+w else x+w//2;sy=y+hh//2;ex=xx if xx>=x+w else xx+ww//2;ey=yy+hhh//2
        dr.line((sx,sy,ex,ey),fill='#3B6256',width=4);ang=0 if ex>=sx else math.pi
        for off in (-.45,.45):
            px=ex-18*math.cos(ang+off);py=ey-18*math.sin(ang+off);dr.line((ex,ey,px,py),fill='#3B6256',width=4)
        if label:
            mx=(sx+ex)//2;my=(sy+ey)//2-14;dr.rectangle((mx-150,my-17,mx+150,my+17),fill='white');dr.text((mx,my),label,font=font(17),fill='#304A40',anchor='mm')
    out=os.path.join(DG,name+'.png');im.save(out);return out
def fig(path,cap,width=6.1):
    p=d.add_paragraph();p.alignment=WD_ALIGN_PARAGRAPH.CENTER;p.paragraph_format.space_after=Pt(2);p.add_run().add_picture(path,width=Inches(width))
    c=d.add_paragraph(style='Body Text');c.alignment=WD_ALIGN_PARAGRAPH.CENTER;c.add_run(cap);c.runs[-1].italic=True;c.runs[-1].font.size=Pt(9)

arch=diagram('architecture','OPTICART SHARED APPLICATION ARCHITECTURE',[
('b',50,230,300,155,['opti_cart','Buyer application'],'actor'),('a',50,470,300,155,['opticart_admin','Seller application'],'actor'),('f',590,300,350,190,['Firebase project','Auth + Cloud Firestore'],'store'),('c',1160,300,280,190,['Cloudinary','Image hosting'],'external')],
[('b','f','catalog, users, orders'),('a','f','products, seller_orders'),('a','c','image upload')])
er=diagram('er','CORE FIRESTORE DATA MODEL',[
('s',45,155,290,150,['SELLER / users','uid, email, role'],'actor'),('p',445,155,355,195,['PRODUCT','productId, sellerId, name','price, stock, active, imageUrls'],'process'),('b',45,495,290,150,['BUYER / users','uid, email, profile'],'actor'),('ad',445,495,355,150,['ADDRESS','addressId, recipient, address'],'store'),('so',1050,155,400,195,['SELLER_ORDER','orderId, sellerId, buyerUid','items[], total, status, payment'],'process'),('oh',1050,495,400,150,['BUYER ORDER HISTORY','orderId, userId, items[], total'],'store')],
[('s','p','owns many'),('b','ad','saves many'),('b','so','places'),('s','so','receives'),('b','oh','views')])
uc=diagram('usecase','USE CASE OVERVIEW',[
('b',25,310,230,120,['Buyer'],'actor'),('s',1240,310,230,120,['Seller'],'actor'),('u1',360,95,300,110,['Register / sign in'],'process'),('u2',790,95,330,110,['Browse / search catalog'],'process'),('u3',360,295,300,110,['Wishlist / cart'],'process'),('u4',790,295,330,110,['Checkout / order history'],'process'),('u5',360,500,300,110,['Publish products'],'process'),('u6',790,500,330,110,['Review / fulfill orders'],'process')],
[('b','u1',''),('b','u2',''),('b','u3',''),('b','u4',''),('s','u5',''),('s','u6','')])
ctx=diagram('context_dfd','CONTEXT DATA FLOW (LEVEL 0)',[
('b',35,285,270,145,['Buyer','opti_cart'],'actor'),('s',35,510,270,145,['Seller','opticart_admin'],'actor'),('sys',590,300,360,210,['Opti Cart','e-commerce system'],'process'),('f',1190,285,270,145,['Firebase','Auth + Firestore'],'store'),('c',1190,510,270,145,['Cloudinary','product images'],'external')],
[('b','sys','browse, cart, checkout'),('sys','f','catalog, users, orders'),('s','sys','product and order actions'),('sys','c','image uploads')])
dfd=diagram('level1_dfd','LEVEL 1 DATA FLOW',[
('b',10,300,200,125,['Buyer'],'actor'),('s',10,520,200,125,['Seller'],'actor'),('a',275,90,255,115,['1.0','Authenticate'],'process'),('p',580,90,300,115,['2.0','Catalog'],'process'),('c',930,90,300,115,['3.0','Cart / checkout'],'process'),('o',580,365,300,125,['4.0','Order fulfillment'],'process'),('u',275,530,255,115,['5.0','Profiles / address'],'process'),('db',1270,270,210,165,['D1','Firestore'],'store')],
[('b','a','identity'),('b','p','search / browse'),('b','c','place order'),('s','p','product data'),('s','o','status updates'),('b','u','profile'),('a','db','users'),('p','db','products'),('c','db','orders'),('o','db','seller_orders'),('u','db','addresses')])
cl=diagram('class','APPLICATION CLASS AND SERVICE VIEW',[
('p',35,130,350,175,['Product','id, name, price, stock','imageUrls, sellerId'],'process'),('o',430,130,350,175,['StoreOrder','documentId, buyer, total','status, payment, date'],'process'),('c',865,95,370,180,['CatalogManager','listen to active products','map Firestore records'],'store'),('f',865,395,370,180,['FirebaseService','buyer auth and checkout','orders + seller_orders'],'external'),('pr',35,430,350,175,['ProductRepository','create/delete products','Cloudinary image upload'],'store'),('sd',430,430,350,175,['StoreDataRepository','seller streams/status','inventory reconciliation'],'store')],
[('c','p','maps'),('f','o','writes'),('pr','p','creates'),('sd','o','reads / updates')])

# Section 1
h('1. INTRODUCTION')
h('1.1 PROJECT SUMMARY',2)
para('Opti Cart is an e-commerce project delivered as two Flutter applications that share a Firebase backend. opti_cart is the buyer-facing storefront. opticart_admin is the seller-facing catalog and order console. This separation keeps customer shopping tasks in the buyer app and seller operations in the admin app while both use the shared product catalog and seller-scoped order records.')
para('A seller creates a product in opticart_admin with title, brand, category, SKU, description, selling price, MRP, stock quantity, return window, product photo, and publish/genuine flags. The photo is uploaded to Cloudinary; the returned URL and seller UID are stored in Firestore. opti_cart listens to active product documents and maps them into its buyer model. Bundled demonstration items remain alongside live shared products.')
h('1.2 PURPOSE',2)
para('This Software Requirements Specification defines the scope, users, functional behavior, data model, architecture, security expectations, test plan, and limitations of the combined Opti Cart and Opticart Admin system. It is intended for the student team, project guide, maintainers, and reviewers. Student names, enrollment numbers, and the report date remain blank in the supplied cover/declaration format for manual completion.')
h('1.3 TECHNOLOGY STACK AND SCOPE',2)
table(['Area','Technology / responsibility'],[
('Mobile UI','Flutter and Dart; Material-based screens in separate buyer and admin applications.'),('Identity','Firebase Authentication. Buyer source supports email/password and Google sign-in; admin source supports seller email/password registration, sign-in, password reset, and sign-out.'),('Shared data','Cloud Firestore in project opti-cart-e3194. Collections include products, seller_orders, orders, and per-user profiles/addresses.'),('Product media','Cloudinary unsigned image upload from admin; Firestore stores image URLs and public asset IDs.'),('Buyer support','Opti Bot chat UI backed by a Gemini service; availability depends on valid API configuration and network access.'),('Development tools','Flutter SDK, Dart, Android Studio/IDE, Firebase Console/CLI, and Cloudinary account configuration.')],[1.3,4.9])
para('Scope covers buyer accounts and shopping, seller accounts and catalog operations, shared product visibility, seller-scoped order records, fulfillment, customer summaries, and data access rules. Production payment processing, courier integration, refunds, seller approval, and multi-image product editing are outside the current implementation.')

# Section 2
h('2. PROJECT MANAGEMENT')
h('2.1 PROJECT PLANNING AND SCHEDULING',2)
para('The project can be managed in short increments. Each increment should be demonstrated on both apps when it changes a shared Firestore contract. The sequence below is a work plan, not a dated historical log.')
h('2.1.1 PROJECT DEVELOPMENT APPROACH',3)
para('An iterative and incremental approach is suitable. Requirements are grouped by user journey, implemented in the app that owns that journey, then checked against the shared Firestore schema and security rules before integrating the other app.')
h('2.1.2 PROJECT PLAN',3)
table(['Phase','Primary work','Deliverable / review point'],[
('1. Requirements','Confirm buyer, seller, catalog, order, payment, and stock expectations.','Agreed SRS and requirement IDs.'),('2. Data/security','Define collection paths, fields, ownership, rules, and indexes.','Reviewed Firestore contract.'),('3. Buyer app','Accounts, browse, details, wishlist/cart, checkout, order history.','Buyer flows connected to Firebase.'),('4. Admin app','Seller auth, products, dashboard, orders, customers, account.','Seller operations connected to Firebase/Cloudinary.'),('5. Integration','Exercise product visibility and seller orders across accounts/devices.','End-to-end integration evidence.'),('6. Verification/release','Run test cases, review rules, resolve defects, prepare builds.','Reviewed release candidate/test record.')],[1.1,2.75,2.35])
h('2.1.3 SCHEDULE REPRESENTATION',3)
table(['Order','Work package','Dependency'],[('1','Requirements and schema agreement','Project start'),('2','Firebase and security setup','1'),('3','Buyer/admin feature increments','2'),('4','Cross-app product and order integration','3'),('5','Functional, security, and stock verification','4'),('6','Documentation and release preparation','5')],[.7,3.2,2.3])
para('The supplied format does not include an approved calendar or effort estimate. Add actual dates and student responsibilities after agreeing on the academic submission plan.')

# Section 3
h('3. SYSTEM REQUIREMENTS STUDY')
h('3.1 USER CHARACTERISTICS',2)
table(['User / role','Typical goals','Access and familiarity'],[
('Buyer','Discover products, compare details, save favorites, manage addresses, place orders, and view history.','Uses shopping apps on a smartphone; signs in to buy live seller products.'),('Seller / admin user','Create/publish products, monitor metrics, review orders, advance fulfillment, and view customers.','Uses Opticart Admin and signs in with the account that owns the records.'),('Project maintainer','Configure Firebase, review rules/indexes, configure Cloudinary, integrate apps, and troubleshoot data contracts.','Requires Flutter/Dart and Firebase development experience.')],[1.15,2.6,2.45])
h('3.2 HARDWARE AND SOFTWARE REQUIREMENTS',2)
table(['Type','Requirement'],[
('Buyer device','Android or iOS smartphone capable of running the Flutter buyer build; internet access for live catalog, sign-in, checkout, and remote support.'),('Seller device','Android or iOS smartphone capable of running the Flutter admin build; gallery access for photo selection and internet for Firebase/Cloudinary.'),('Development workstation','Computer able to run configured Flutter/Dart SDK, IDE, emulator or attached device, and build artifacts.'),('Cloud services','One Firebase project with Authentication and Firestore; Cloudinary account with appropriately restricted upload preset.'),('Network','Reliable internet is needed for remote workflows; checkout or image upload should not be treated as successful until confirmed.')],[1.25,5.0])
para('Minimum CPU, memory, Android API, and iOS deployment targets are not explicitly specified in the supplied files; confirm them from the final platform build settings before release.')

# Section 4
h('4. SYSTEM ANALYSIS')
h('4.1 STUDY OF CURRENT SYSTEM',2)
para('The buyer application listens to active Firestore product documents and merges them with its bundled demonstration catalog. The admin application creates seller-owned products in the shared products collection and uploads product photos to Cloudinary. Buyer checkout writes a buyer-facing orders record and creates seller-scoped seller_orders records for Firestore-backed items grouped by seller.')
para('The seller console filters products and orders by the authenticated seller UID. Dashboard metrics and customer summaries come from the seller’s product/order streams. Orders are sorted newest first in the admin UI. The supplied code also has a client-side inventory reconciliation service, but its contract does not match the latest buyer order shape and rules; stock synchronization remains unverified.')
h('4.2 PROBLEM AND WEAKNESS OF CURRENT SYSTEM',2)
para('Separate buyer and seller apps require an exact shared contract for product identifiers, order ownership, payment metadata, inventory changes, and Firestore rules. A buyer order without a seller UID and Firestore product ID cannot be safely assigned to a seller.')
for x in [
 'The buyer catalog also contains demo products; those are not seller-owned and must not generate seller orders.',
 'Buyer seller-order lines use productId/firestoreId and do not set top-level productId or item.id. Admin stock reconciliation expects top-level productId and item.id.',
 'Buyer rules permit seller updates to a limited list of fulfillment fields. The admin inventory reconciler also writes inventory markers, which the buyer rules do not allow.',
 'Buyer writes paymentTransactionId/paymentReferenceId while the admin model looks for paymentReference/transactionId; payment references may therefore appear blank in the seller order card.',
 'The UPI screen checks a locally hard-coded PIN and generates a local reference; this is not evidence of a completed bank transaction.',
 'Admin product repository currently creates and deletes product records; editing existing details and deleting Cloudinary assets are not present.'
]:bullet(x)
h('4.3 FEASIBILITY STUDY',2)
table(['Dimension','Assessment'],[
('Technical','Feasible with Flutter, Firebase Auth/Firestore, and Cloudinary. Cross-app fields and security rules must be maintained together.'),('Operational','Split roles are understandable for buyers/sellers. Sellers must use individual accounts to preserve ownership boundaries.'),('Economic','Managed services avoid operating custom infrastructure; actual cost depends on Firebase/Cloudinary usage and any paid AI/payment services. No estimate is asserted.'),('Schedule','Incremental development is practical; shared-schema changes depend on both apps and rules being updated together.'),('Security/privacy','UID-based Firestore rules can restrict private data. Production use requires reviewed rules, protected credentials, and no public test-mode access.')],[1.2,5.0])
h('4.4 REQUIREMENT VALIDATION',2)
para('The following requirements distinguish implemented code from integration work still needing verification.')
table(['ID','Requirement','App','Source status'],[
('FR-01','Register, sign in/out, recover account.','Both','Screens/services present; buyer includes email and Google sign-in.'),('FR-02','Restrict seller catalog/orders to authenticated seller UID.','Admin','Queries are seller-scoped; deployed rules must match.'),('FR-03','Create product with details, stock, category, photo, publish flag.','Admin','Implemented; photo hosted on Cloudinary.'),('FR-04','Show active shared products with image, title, price, category, description, stock.','Buyer','Live catalog listener implemented alongside demo data.'),('FR-05','Search/filter/sort catalog and view product detail.','Buyer','Implemented in buyer UI.'),('FR-06','Manage wishlist and cart quantities.','Buyer','Implemented.'),('FR-07','Create buyer history and seller-scoped order records with product IDs.','Buyer','Implemented in uploaded source; requires matching auth/rules/catalog.'),('FR-08','Show seller orders newest first and advance fulfillment status.','Admin','Implemented for seller_orders; actions show Processing→Shipped→Delivered.'),('FR-09','Show store summary and customer summaries from seller orders.','Admin','Implemented from current seller streams.'),('FR-10','Deduct quantity once and restore once on cancellation.','Shared','Integration requirement; buyer/admin fields and rules do not align.'),('FR-11','Persist payment choice/status/reference.','Shared','COD metadata present; UPI flow is a local demo, not settlement.'),('FR-12','Maintain profile, addresses, history, preferences, support chat.','Buyer','Screens/services present; AI support depends on external configuration.')],[.5,2.55,.8,2.4],8)
h('4.5 FUNCTIONAL SYSTEM',2)
h('4.5.1 E-R DIAGRAM',3);para('The entities show the principal Firestore records and their ownership. Buyer order history is separate from seller operational orders.')
fig(er,'Figure 1. Core Firestore entities and relationships.')
h('4.5.2 USE CASE DIAGRAM',3);para('Buyers and sellers use separate app surfaces over shared backend data.')
fig(uc,'Figure 2. Buyer and seller use cases.')
h('4.5.3 DATA FLOW DIAGRAM',3);para('At system boundary, buyers and sellers exchange catalog, profile, checkout, and fulfillment data through their apps. Firebase stores identity and business records; Cloudinary hosts product images.')
fig(ctx,'Figure 3. Context data flow (Level 0).')
h('4.5.3.1 FIRST LEVEL DATA FLOW DIAGRAM',3);para('The level-one view separates authentication, catalog, checkout, fulfillment, and profile/address activities. Firestore is shared, with access controlled by ownership and security rules.')
fig(dfd,'Figure 4. First-level data flow.')
h('4.5.4 CLASS DIAGRAM',3);para('This conceptual service/class view reflects the main models and repository responsibilities in the source.')
fig(cl,'Figure 5. Main models and service responsibilities.')
h('4.6 DATA MODELING',2)
table(['Collection / entity','Important fields','Purpose / access'],[
('products/{productId}','name/title, brand, category, sku, description, price, discountPrice, originalPrice, stock, imageUrls/imageUrl, sellerId, active, deliveryLabel, returnDays, isGenuine, rating, reviewCount, createdAt, updatedAt','Shared catalog. Buyers read active records; seller manages records owned by own UID.'),('seller_orders/{docId}','orderId, sellerId, buyerUid/userId, buyerName/email, items[], itemCount, totalAmount, payment fields, deliveryAddress, status, createdAt','Operational order per seller; buyer creates and seller reads/updates permitted fulfillment fields.'),('orders/{docId}','orderId, userId, userEmail/name, items[], totalAmount, payment fields, deliveryAddress, sellerIds, sellerOrderIds, status, createdAt','Combined buyer order history; readable by the owning buyer.'),('users/{uid}','uid, name, email, role, createdAt, lastLogin, preferences','User profile/settings; addresses may be under users/{uid}/addresses.'),('addresses subcollection','addressId, recipient, contact/address fields, default flag','Saved shipping locations scoped to one buyer.'),('Cloudinary asset','Image URL and public asset identifier in Firestore','Image bytes live outside Firestore; Firestore stores references.')],[1.3,2.65,2.15],8)
para('The buyer order item contract uses productId and firestoreId. Admin inventory code expects top-level productId and item.id. These field paths must be reconciled before product stock can be considered authoritative after checkout.')
h('4.7 MAIN MODULES OF NEW SYSTEM',2)
table(['Module','App','Responsibilities'],[
('Authentication/profile','Both','Account creation/sign-in, sign-out, password recovery, user access.'),('Catalog administration','Admin','Enter product details, select/upload photo, publish, list and delete seller-owned products.'),('Buyer catalog/detail','Buyer','Listen for active products, merge demo catalog, filter/search/sort, display prices and details.'),('Wishlist/cart','Buyer','Save favorites, adjust quantity, calculate cart summary.'),('Checkout/history','Buyer','Choose address/payment, write buyer and seller order records, display order history.'),('Dashboard/orders','Admin','Summarize store data, newest-first order list, filters, fulfillment status.'),('Customer summaries','Admin','Aggregate customers from seller orders.'),('Inventory reconciliation','Shared','Intended atomic deduction/restock; requires aligned schema and rule changes.'),('Settings/support','Buyer','Preferences, addresses, profile, and AI chat subject to service configuration.')],[1.5,.85,3.75],8)

# Section 5
h('5. SYSTEM DESIGN')
para('The apps are separate Flutter clients with role-specific screens and one shared backend. Firebase Authentication supplies the signed-in UID. Firestore rules and owner-filtered queries control business data. The admin app sends selected image bytes to Cloudinary, then stores returned URLs and asset IDs in the product document.')
fig(arch,'Figure 6. Shared backend architecture.')
h('5.1 APPLICATION DESIGN',2)
table(['Application','Navigation and key screens'],[
('opti_cart buyer','Splash/onboarding and auth; Home catalog; Wishlist; Cart/checkout; Product detail; Profile; shipping addresses; order history; support chat.'),('opticart_admin seller','Splash/auth gate; seller sign-in/sign-up and reset; Dashboard; Products/add dialog; Orders; Customers; More/account and sign-out.')],[1.5,4.75])
h('5.2 SHARED DATA AND INTEGRATION DESIGN',2)
para('Product document IDs are stable product identities. sellerId identifies ownership; active controls buyer visibility. Checkout must retain the Firestore product ID and seller UID in every seller-order item. The intended inventory operation reads the seller order and product in one transaction, verifies ownership and available stock, subtracts quantity, and writes an idempotency marker. Cancellation should restore stock only once. The supplied code/rules disagree on these fields; the two app teams must update the contract together.')
h('5.3 SECURITY DESIGN',2)
for x in [
 'Buyers may list active products; sellers may access only their own records under matching rules.',
 'Product writes must require sellerId == request.auth.uid and prohibit owner reassignment.',
 'Buyer order history must be buyer-owned; seller orders must be seller-scoped and limited to the intended buyer/seller reads.',
 'Profiles and address subcollections must be restricted to their owner; never deploy unrestricted test-mode rules.',
 'Mark payment completed only after trusted provider confirmation; a local PIN or generated reference does not prove settlement.',
 'Restrict Cloudinary unsigned upload formats, sizes, and usage; keep private service credentials out of mobile code.'
]:bullet(x)
h('5.4 USER INTERFACE DESIGN',2)
para('Both mobile interfaces use portrait-first layouts and bottom navigation. Buyer screens emphasize product images, pricing, search/filter, favorites, cart, and checkout. Admin screens present store metrics, product cards, order status cards, customer summaries, and product entry. Validation should reject missing required values, invalid prices, negative stock, and absent photos.')

# Section 6
h('6. TESTING')
para('This is a proposed verification plan, not a claim that the listed tests have already been run. Add build number, device, result, defect, and date after execution.')
h('6.1 TEST PLAN',2)
table(['Item','Plan'],[
('Scope','Accounts, catalog, image URLs, cart/checkout, order records, status updates, access control, and stock behavior.'),('Environment','Buyer and seller accounts in the same Firebase project, test rules, Android devices/emulators, Cloudinary test preset, network.'),('Entry criteria','Both builds initialize the same Firebase project; auth and rules are configured; test users/products are prepared.'),('Exit criteria','Critical cross-app cases pass, unauthorized access is denied, seller sees correct orders, and stock is verified without double deduction.'),('Evidence','Case, build, role, setup, result, screenshot/log, defect, tester/date.')],[1.3,4.95])
h('6.2 TESTING STRATEGY',2)
para('Use widget/unit checks for input and mapping logic, integration checks for Firebase streams/repositories, end-to-end cases across buyer and seller devices, and rules checks using different UIDs. Treat the UPI screen as a UI demonstration until a production gateway and trusted verification exist.')
h('6.3 TESTING METHODS',2)
for x in [
 'Functional testing: compare stored records and visible outcomes with each requirement.',
 'Boundary testing: empty fields, invalid prices, missing image, zero/high quantities, and stock below requested quantity.',
 'Authorization testing: buyer, seller A, seller B, signed-out sessions, and direct reads of another owner’s records.',
 'Integration testing: publish from admin, observe in buyer app, place an order, and confirm it appears to the correct seller.',
 'Consistency testing: verify live updates, retries, cancellation, duplicate listeners, and inventory idempotency.',
 'Usability review: readable controls, validation/errors, loading/empty states, and accessible touch targets.'
]:bullet(x)
h('6.4 TESTING CASES',2)
table(['ID','Scenario / setup','Expected result'],[
('TC-01','Create seller account and sign in.','Auth succeeds; admin stays gated until signed in.'),('TC-02','Seller A opens catalog/orders with Seller B records present.','Only A records appear; reads of B records are denied.'),('TC-03','Create published product with all fields and photo.','Cloudinary URL returned; Firestore contains URL, owner, active, price/category/SKU/stock.'),('TC-04','Open buyer app after publication.','Active product appears with correct photo, title, price/MRP, category and detail.'),('TC-05','Set a product inactive.','Buyer no longer lists it; owner can still access own record.'),('TC-06','Search/filter/sort mixed live and demo catalog.','Results match controls; product identity stays stable.'),('TC-07','Wishlist and add live product to cart, change quantity.','Correct item and totals are retained; demo items create no seller orders.'),('TC-08','Place COD order for one seller’s live items.','Buyer history and seller order contain IDs, owner, quantities, totals, and pending payment.'),('TC-09','Place a cart with two sellers.','Separate seller orders are created and scoped to each seller.'),('TC-10','Advance order Processing→Shipped→Delivered.','Status persists; admin list remains newest first.'),('TC-11','Order 2 from stock 5; cancel where allowed.','Exactly one deduction yields 3; cancellation restores to 5 once. Verify aligned rules/payload first.'),('TC-12','Buyer A requests Buyer B history/address.','Firestore denies access.'),('TC-13','Order inactive/stale-price/out-of-stock product.','Checkout is rejected and not reported as successful.'),('TC-14','Check payment metadata.','COD remains pending; UPI not represented as settlement without trusted verification.'),('TC-15','Sign out and reopen admin.','Private seller screens require authentication.')],[.5,2.25,3.45],8)

# Section 7: embed all supplied screen images in order.
h('7. SCREEN SHOTS')
para('These supplied screenshots illustrate the two application interfaces. Displayed sample values are visual examples, not verified production records or test evidence.')
h('7.1 OPTI_CART BUYER APPLICATION',2)
bc=['Buyer launch screen.','Buyer account creation form.','Buyer sign-in form.','Home catalog with search, categories, and product cards.','Wishlist.','Cart and price summary.','Profile and account actions.','Product detail with image, price, stock, and description.','Checkout address and payment-method selection.','Buyer order history.']
ac=['Admin splash screen.','Seller account creation form.','Seller sign-in and password reset entry point.','Seller dashboard and recent order summary.','Product catalog and category filters.','Add-product form with photo selection and publish settings.','Seller order list and fulfillment status.','Customer summary list.','Seller account and sign-out screen.']
def screens(folder,count,captions,label):
    files=sorted(glob.glob(os.path.join(folder,'Sec-*.png')),key=lambda p:int(re.search(r'Sec-(\d+)',os.path.basename(p)).group(1)))
    if len(files)!=count:raise RuntimeError(f'Expected {count} screenshots; found {len(files)}')
    for j in range(0,count,2):
        t=d.add_table(rows=1,cols=2);t.alignment=WD_TABLE_ALIGNMENT.CENTER;t.autofit=False
        for k in range(2):
            i=j+k;c=t.rows[0].cells[k];c.width=Inches(3.05);c.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.TOP;c.text=''
            if i>=count:continue
            p=c.paragraphs[0];p.alignment=WD_ALIGN_PARAGRAPH.CENTER;p.paragraph_format.space_after=Pt(3);p.add_run().add_picture(files[i],width=Inches(2.68))
            cp=c.add_paragraph(style='Body Text');cp.alignment=WD_ALIGN_PARAGRAPH.CENTER;cp.add_run(f'{label} Screen {i+1}. {captions[i]}');cp.runs[-1].italic=True;cp.runs[-1].font.size=Pt(8)
        for c in t.rows[0].cells:
            m=OxmlElement('w:tcMar')
            for side in ['top','start','bottom','end']:
                e=OxmlElement(f'w:{side}');e.set(qn('w:w'),'40');e.set(qn('w:type'),'dxa');m.append(e)
            c._tc.get_or_add_tcPr().append(m)
        if j+2<count:d.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
screens(BUYER,10,bc,'Buyer')
pb=d.add_paragraph();pb.add_run().add_break(WD_BREAK.PAGE)
h('7.2 OPTICART_ADMIN SELLER APPLICATION',2)
screens(ADMIN,9,ac,'Admin')

# Section 8
h('8. LIMITATION AND FUTURE ENHANCEMENT')
h('8.1 CURRENT LIMITATIONS',2)
for x in [
 'Payment: the UPI-style screen checks a hard-coded PIN locally and creates a synthetic reference; no bank transaction or server settlement is verified.',
 'Inventory: buyer order item IDs use productId/firestoreId; admin reconciliation expects top-level productId and item.id; buyer rules do not permit the inventory marker updates in admin logic. Do not rely on stock deduction until schema/rules are aligned and tested.',
 'Payment references: buyer and admin use different Firestore field names for transaction references, so the admin order detail may not display the reference written by the buyer app.',
 'Product maintenance: admin supports create/list/delete; editing existing details, multiple images, and Cloudinary asset cleanup are absent.',
 'Buyer catalog contains bundled demo products which seller accounts do not control.',
 'Order, payment, and stock views depend on compatible fields and deployed Firestore rules/indexes.',
 'AI support depends on external API configuration, availability, and usage limits.'
]:bullet(x)
h('8.2 FUTURE ENHANCEMENTS',2)
for x in [
 'Integrate a production payment gateway with server-verified transaction status, idempotent callbacks, and refunds.',
 'Align seller-order schema and rules; use one trusted atomic inventory owner for deduction/restock.',
 'Add product editing, multiple photos, image cleanup, variants, and category management.',
 'Add shipping/tracking integration, order notifications, cancellation/returns, and customer communications.',
 'Add trusted reviews/ratings, catalog analytics, exports, and role-based admin tools.',
 'Automate Firestore rules emulator and cross-app integration cases for ownership, orders, stock, cancellation, and retries.'
]:bullet(x)

# Section 9 and references
h('9. CONCLUSION AND DISCUSSION')
para('Opti Cart and Opticart Admin provide complementary buyer and seller workflows over one Firebase project. The buyer app consumes active seller products and writes seller-scoped order records; the admin app publishes products, displays seller orders, summarizes store activity, and manages fulfillment. Cloudinary hosts product images while Firestore stores their references and business data.')
para('The shared product model is present in the supplied source. The key remaining verification point is order-to-inventory consistency: buyer line-item identifiers, admin reconciliation expectations, and Firestore update rules must agree before stock can be claimed to update reliably. Payment should likewise be described as a demonstration until a real provider is integrated. This SRS provides both app teams a common baseline for implementation and validation.')
h('10. REFERENCES')
for ref in [
 '[1] RK University, School of Engineering. “project-format.docx,” project-report format supplied by the student, accessed 13 December 2026.',
 '[2] “OPTI_CART.zip,” latest buyer application source archive: Flutter/Dart code, Firebase service, catalog manager, cart/profile screens, Firestore rules and setup guide, supplied for this SRS, accessed 13 December 2026.',
 '[3] “opticart_admin” workspace source: Flutter/Dart code, Firebase schema, product/order repositories, inventory sync service, Firestore rules and indexes, accessed 13 December 2026.',
 '[4] “OPTI_CART IMAGES.zip,” buyer application screenshots Sec-1 through Sec-10, supplied for this SRS, accessed 13 December 2026.',
 '[5] “OPTICART_ADMIN_IMAGES.zip,” seller/admin screenshots Sec-1 through Sec-9, supplied for this SRS, accessed 13 December 2026.'
]:para(ref)

# Fill project-format TOC with native PAGEREF fields; Word refreshes page numbers on open.
for level,text,name,num in toc:
    row=tt.add_row();row.cells[0].width=Inches(5.45);row.cells[1].width=Inches(.8)
    p=row.cells[0].paragraphs[0];p.paragraph_format.space_after=Pt(1);p.paragraph_format.space_before=Pt(1);p.paragraph_format.left_indent=Inches((level-1)*.18)
    r=p.add_run(text);r.font.name='Times New Roman';r.font.size=Pt(9.5);r.bold=(level==1)
    if level==1:shade(row.cells[0],'F2F5F3');shade(row.cells[1],'F2F5F3')
    p=row.cells[1].paragraphs[0];p.alignment=WD_ALIGN_PARAGRAPH.CENTER
    r=p.add_run();r.font.name='Times New Roman';r.font.size=Pt(9.5);field(r,f'PAGEREF {name} \\h','1')
footer=d.sections[-1].footer.paragraphs[0];footer.alignment=WD_ALIGN_PARAGRAPH.CENTER
for r in list(footer.runs):r.text=''
r=footer.add_run();r.font.name='Times New Roman';r.font.size=Pt(9);field(r,'PAGE','1')
up=d.settings.element.find(qn('w:updateFields'))
if up is None:up=OxmlElement('w:updateFields');d.settings.element.append(up)
up.set(qn('w:val'),'true')
for nm in ['Normal','Body Text']:
    try:
        st=d.styles[nm];st.font.name='Times New Roman';st._element.rPr.rFonts.set(qn('w:eastAsia'),'Times New Roman')
        if nm=='Body Text':st.font.size=Pt(11)
    except KeyError:pass
d.core_properties.title='Opti Cart and Opticart Admin Software Requirements Specification'
d.core_properties.subject='Combined buyer and seller application SRS'
d.core_properties.author='';d.core_properties.keywords='Opti Cart, opticart_admin, SRS, Flutter, Firebase'
d.save(OUT)
print('WROTE',OUT,os.path.getsize(OUT),'bytes')
print('TOC entries',len(toc),'tables',len(d.tables),'sections',len(d.sections),'screenshots',19,'diagrams',6)
