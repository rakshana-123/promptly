import json
from PIL import Image
G={"Image":"Cinematic,Portrait,Product Photography,Architecture,Fashion,Luxury Cars,Real Estate,Food,Anime",
"Video":"Ads,Reels,Short Films,Cinematic Videos","Coding":"Flutter,React,Next.js,Node.js,SaaS",
"ChatGPT":"Marketing,Business,Productivity,Resume,Interview"}
T={"Image":[("Golden hour","A {c} image at golden hour, soft rim light, 85mm lens, shallow depth of field, natural colour."),("Studio minimal","A minimal {c} studio shot, seamless backdrop, one large softbox, crisp detail."),("Neon night","A {c} scene at night, neon reflections on wet surfaces, 35mm, high contrast."),("Editorial","A magazine-style {c} composition, generous negative space, muted palette."),("Aerial view","A top-down {c} composition, strong geometry, long shadows, ultra detailed.")],
"Video":[("Hook first","Write a 15-second {c} script. Open with a 2-second visual hook, give 4 shots with camera moves, end on one clear action."),("Story arc","Storyboard a {c} piece in 6 shots: setup, tension, payoff. Give framing, motion and sound for each."),("Product ad","Write a 20-second {c} ad: problem, product moment, proof, call to action. List shots and on-screen text."),("Slow reveal","A {c} sequence with a slow dolly-in, volumetric light, reveal the subject in the final 3 seconds.")],
"Coding":[("Code review","Act as a senior {c} engineer. Review my code for bugs, performance and security, then show fixes.\n\nCode:\n[paste]"),("Feature builder","Build [feature] in {c}. List the files, then give complete code with error handling and tests."),("Debugger","I get this error in {c}: [error]. Explain the root cause, then give the smallest fix."),("Architecture plan","Design the architecture of a [app] using {c}. Cover folders, data flow and trade-offs.")],
"ChatGPT":[("Expert coach","Act as a {c} coach. Ask me 3 questions about my goal, then give a one-week action plan."),("Sharpen my draft","Improve this {c} draft. Make it clear and specific, and explain each change.\n\n[paste]"),("Idea generator","Give 10 {c} ideas for [context], ranked by effort and impact."),("Checklist","Create a practical {c} checklist for [situation], with common mistakes.")]}
P=[];C=[];n=0
for i,(g,s) in enumerate(G.items()):
    for j,c in enumerate(s.split(',')):
        k=len(C); img=f"assets/images/c{k}.png"
        a=((60+k*47)%200,(40+k*83)%180,(120+k*29)%240); b=((200+k*31)%255,(90+k*53)%220,(180+k*71)%255)
        m=Image.new('RGB',(2,2)); m.putdata([a,b,b,a]); m.resize((480,600),2).save(img)
        C.append({"name":c,"group":g,"image":img})
        for t,p in T[g]:
            n+=1
            P.append({"id":str(n),"title":f"{t}: {c}","description":f"{t} prompt for {c.lower()}.","category":c,"tags":[g.lower(),c.lower(),t.lower()],"image":img,"likes":(n*37)%900,"copies":(n*13)%400,"prompt":p.format(c=c.lower() if g!="Coding" else c)})
json.dump(P,open('assets/data/prompts.json','w'));json.dump(C,open('assets/data/categories.json','w'))
m=Image.new('RGB',(1024,1024),(99,102,241))
from PIL import ImageDraw,ImageFont
d=ImageDraw.Draw(m);d.rounded_rectangle((192,232,832,720),120,fill='white');d.polygon([(320,700),(320,850),(480,700)],fill='white')
d.text((512,470),"P",fill=(99,102,241),anchor='mm',font=ImageFont.truetype('assets/fonts/Inter.ttf',360));m.save('assets/images/icon.png')
print(len(P),len(C))
