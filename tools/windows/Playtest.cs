using System;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;
using System.Web.Script.Serialization;
using System.Globalization;

[assembly: AssemblyTitle("Soul-do PC Playtest")]
[assembly: AssemblyVersion("231.0.0.0")]

internal sealed class Playtest : Form
{
    const string Title = "Soul-do  /  PC Playtest";
    static readonly string Local = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
    static readonly string Home = AppDomain.CurrentDomain.BaseDirectory;
    static readonly string Installed = Path.Combine(Local, "Programs", "Soul-do-v231", "Soul-do.exe");
    static readonly string[] Paths = {
        Installed, Path.Combine(Home, "Soul-do.exe"), Path.Combine(Home,"Soul-do-Windows-v231","Soul-do.exe")
    };
    static readonly Color Ink = Color.FromArgb(12,24,38), Card = Color.FromArgb(22,43,60),
        Mint = Color.FromArgb(121,222,199), Gold = Color.FromArgb(246,205,129),
        TextColor = Color.FromArgb(234,241,244), Subtle = Color.FromArgb(175,197,209);
    readonly string folder, saves, ticks;
    readonly bool demo;
    readonly Timer timer = new Timer();
    readonly CheckedListBox quests = new CheckedListBox();
    readonly Label counts, state, status, summary, guide, saved;
    readonly Button play;
    readonly TextBox notes;
    readonly Stopwatch elapsed = new Stopwatch();
    readonly HashSet<int> marks = new HashSet<int>();
    readonly string[] names;
    readonly string[] tips = {
        "Sundan ang unang tawag, pagpunta sa barangay at pagbukas ng susunod na kaso.",
        "Ihambing ang napiling ebidensiya, tala sa journal at resulta sa bawat lugar.",
        "I-check ang mga tawag at clue, pati ang epekto ng desisyon sa susunod na kaso.",
        "Bantayan ang layunin at bagong tala pagkatapos lumipat ng distrito.",
        "Subukan ang mga gamit at puzzle. I-load muli ang save pagkatapos ng isang kaso.",
        "Sa Hasyenda, suriin ang hagdan, taguan, checkpoint at gantimpala ng boss.",
        "Sa Laot, subukan ang kamera, rekorder, pag-uugnay ng mga bakas at labanan.",
        "Pakinggan ang mga tape at tiyaking nananatili ang tamang signal kapag nag-load.",
        "Kunin ang bakas sa unang lugar. Sundan ang gabay sa ikalawang lugar at ihambing.",
        "Suriin ang huling desisyon, credits at teaser. Bumalik sa save at tingnan ang reward."
    };

    int current=-1, seconds;
    Process game;
    StreamWriter memory;
    string prefix;
    int peak;
    string Resource(string name)
    {
        using (var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
        using (var reader = new StreamReader(stream)) return reader.ReadToEnd().Trim();
    }
    Label Caption(string text,int x,int y,int w,int h,float size,Color color,bool bold)
    {
        var label = new Label { Text=text, Bounds=new Rectangle(x,y,w,h), ForeColor=color,
            Font=new Font("Segoe UI",size,bold?FontStyle.Bold:FontStyle.Regular), TextAlign=ContentAlignment.MiddleLeft };
        Controls.Add(label);
        return label;
    }
    Button Action(string text,int x,int y,int w,Color color,EventHandler handler)
    {
        var button = new Button {Text=text, Bounds=new Rectangle(x,y,w,38), BackColor=color,
            ForeColor=color==Card?TextColor:Ink, FlatStyle=FlatStyle.Flat, Cursor=Cursors.Hand,
            Font=new Font("Segoe UI",10,FontStyle.Bold)};
        button.FlatAppearance.BorderSize=0;
        button.Click+=handler;
        Controls.Add(button);
        return button;
    }
    void WriteReport(string path, string text)
    {
        var next=path+"."+Guid.NewGuid().ToString("N")+".tmp";
        File.WriteAllText(next,text,new UTF8Encoding(true));
        if(File.Exists(path)) File.Replace(next,path,null);
        else File.Move(next,path);
    }
    void SaveNote()
    {
        if (current>=0 && notes.Modified)
        {
            WriteReport(Path.Combine(folder,String.Format("Q{0:D3}.txt",current+1)),notes.Text);
            notes.Modified=false;
        }
    }
    void Pick(int index)
    {
        if(index<0 || index==current) return;
        SaveNote();
        current=index;
        guide.Text=tips[index/10];
        var path=Path.Combine(folder,String.Format("Q{0:D3}.txt",index+1));
        notes.Text=File.Exists(path)?File.ReadAllText(path):"";
        notes.Modified=false;
        summary.Text=names[index];
    }
    void RefreshCount()
    {
        counts.Text=marks.Count+" / 100   •   Kinumpirma ng tester";
        saved.Text="Slot 1   •   "+ReadProgress();
    }
    void SaveMarks()
    {
        var lines=new StringBuilder();
        for(int i=0;i<names.Length;i++)
            lines.AppendLine((marks.Contains(i)?"[x] ":"[ ] ")+names[i]);
        WriteReport(ticks,lines.ToString());
        RefreshCount();
    }
    static int Number(object value,params string[] keys)
    {
        foreach(string key in keys)
        {
            var row=value as IDictionary;
            if(row==null || !row.Contains(key)) return 0;
            value=row[key];
        }
        return Convert.ToInt32(value);
    }
    static int Progress(object data)
    {
        if(Number(data,"quest")<12)return 0;
        if(Number(data,"life","q")<11)return 1;
        int school=Number(data,"season","q3");
        if(school<7)return 2;
        if(school<10)return 3;
        int count=4;
        int arc=Number(data,"city","arc");
        if(arc<18)return count+Math.Max(0,arc/3);
        count=10;
        foreach(var pair in new[]{"salina:case","salina:chapter","salina:book","gabi:episode",
            "gabi:eresa:n","gabi:eresa:coast","gabi:eresa:radio","gabi:eresa:uling","gabi:eresa:finale"})
        {
            int n=Number(data,pair.Split(':'));
            if(n<0 || n>10)throw new FormatException();
            count+=n;
            if(n<10)break;
        }
        return count;
    }
    string ReadProgress()
    {
        try
        {
            string path=Path.Combine(saves,"Godot","app_userdata","Soul-do- Exorcism on a Budget","san_isidro_1.json");
            if(!File.Exists(path))return "Wala pang test save";
            int n=Progress(new JavaScriptSerializer().DeserializeObject(File.ReadAllText(path)));
            return "Tinatayang "+n+" / 100 sa save";
        }
        catch(Exception){return "Hintayin ang susunod na save";}
    }

    Playtest(bool test)
    {
        demo=test;
        folder=test?Path.Combine(Path.GetTempPath(),"Playtest-"+Guid.NewGuid().ToString("N")):
            Path.Combine(Local,"Soul-do Playtest","v231");
        saves=Path.Combine(folder,"Profile");
        ticks=Path.Combine(folder,"Checklist.txt");
        Directory.CreateDirectory(saves);
        names=Resource("quests.txt").Split(new[]{'\r','\n'},StringSplitOptions.RemoveEmptyEntries);
        if(names.Length!=100)throw new InvalidDataException();
        if(File.Exists(ticks))
        {
            var lines=File.ReadAllLines(ticks);
            for(int i=0;i<Math.Min(names.Length,lines.Length);i++)
                if(lines[i]=="[x] "+names[i])marks.Add(i);
        }
        Text=Title;
        BackColor=Ink;
        ForeColor=TextColor;
        Font=new Font("Segoe UI",10);
        StartPosition=FormStartPosition.CenterScreen;
        AutoScroll=true;
        FormBorderStyle=FormBorderStyle.FixedSingle;
        MaximizeBox=false;
        AutoScaleMode=AutoScaleMode.None;
        var work=Screen.PrimaryScreen.WorkingArea;
        ClientSize=new Size(Math.Min(940,work.Width-32),Math.Min(600,work.Height-60));
        Caption("SOUL-DO",24,13,158,45,21,Gold,true);
        Caption("PC   /   PLAYTEST     •     v231",186,21,310,32,10,Mint,true);
        counts=Caption("",520,20,393,32,13,TextColor,true);
        Caption("MGA KASO",26,68,130,26,10,Mint,true);
        saved=Caption("",154,68,310,26,10,Subtle,false);
        quests.Bounds=new Rectangle(26,104,428,402);
        quests.BorderStyle=BorderStyle.None;
        quests.BackColor=Card;
        quests.ForeColor=TextColor;
        quests.Font=new Font("Segoe UI",11);
        quests.HorizontalScrollbar=true;
        quests.IntegralHeight=true;
        quests.CheckOnClick=false;
        for(int i=0;i<names.Length;i++) quests.Items.Add(names[i],marks.Contains(i));
        Controls.Add(quests);
        quests.SelectedIndexChanged+=delegate { Pick(quests.SelectedIndex); };
        quests.ItemCheck+=delegate(object sender,ItemCheckEventArgs e){

            if(e.NewValue==CheckState.Checked)marks.Add(e.Index);else marks.Remove(e.Index);
            SaveMarks();
        };
        Caption("Pumili ng kaso at pindutin ang Space para i-check.",26,507,438,33,9.5f,Subtle,false);
        Action("Susunod na kulang",26,546,202,Card,delegate {
            for(int i=0;i<100;i++)if(!marks.Contains(i)){quests.SelectedIndex=i;quests.Focus();return;}
        });
        Action("Mga lokal na tala",241,546,213,Card,delegate {
            SaveNote();SaveMarks();
            Process.Start(new ProcessStartInfo(folder){UseShellExecute=true});
        });
        summary=Caption("",480,64,440,58,14,Gold,true);
        guide=Caption("",480,120,430,71,10.5f,TextColor,false);
        Caption("TALA NG TESTER",480,204,430,22,10,Mint,true);
        notes=new TextBox {Bounds=new Rectangle(480,235,430,91),Multiline=true,ScrollBars=ScrollBars.Vertical,
            Font=new Font("Segoe UI",10),BackColor=Card,ForeColor=TextColor,BorderStyle=BorderStyle.FixedSingle,MaxLength=4000};
        Controls.Add(notes);
        notes.Leave+=delegate { SaveNote(); };
        Caption("Itala ang lugar, ginawa mo at anumang problema.",480,329,430,28,9.5f,Subtle,false);
        Caption("PAGSUBOK SA PC",480,375,430,24,10,Mint,true);
        state=Caption("Hiwalay ang test save. Gamitin ang Slot 1 at iisang karakter. Ikaw lang ang maglalagay ng mga tsek.",480,401,433,59,10,TextColor,false);
        status=Caption("Target sa laptop    30 minuto   /   Low   /   1280 × 720",480,465,430,62,10,Gold,false);
        play=Action("Simulan ang test",480,546,205,Gold,delegate { Launch(); });
        Action("I-save ang tala",697,546,213,Card,delegate {
            SaveNote();SaveMarks();
            MessageBox.Show("Nasa lokal na folder ang checklist at tala ng bawat kaso.",Title);
        });
        quests.SelectedIndex=0;
        for(int i=0;i<100;i++)if(!marks.Contains(i)){quests.SelectedIndex=i;break;}
        RefreshCount();
        timer.Interval=1000;
        timer.Tick+=delegate { Sample(); };
        FormClosing+=delegate(object sender,FormClosingEventArgs e){
            if(game!=null) {
                e.Cancel=true;
                MessageBox.Show("Isara muna ang laro para maisulat ang huling resulta.",Title);
                return;
            }
            SaveNote();
            SaveMarks();
        };
    }

    void TestChecklist()
    {
        if (!demo) throw new InvalidOperationException();
        string suite=Path.Combine(folder,"test-results.txt");
        for(int v=0;v<=100;v++)
        {
            var home=new Dictionary<string,object>();
            var root=new Dictionary<string,object>();
            var h=new Dictionary<string,object>();
            var s=new Dictionary<string,object>();
            root["quest"]=v>0?12:0;
            root["life"]=new Dictionary<string,int>{{"q",v>=2?11:0}};
            root["season"]=new Dictionary<string,int>{{"q3",v>=4?10:(v>=3?7:0)}};
            root["city"]=new Dictionary<string,int>{{"arc",Math.Max(0,Math.Min(18,(v-4)*3))}};
            root["salina"]=s;
            root["gabi"]=home;
            home["eresa"]=h;
            int step=10;
            foreach(string field in new[]{"case","chapter","book","episode","n","coast","radio","uling","finale"})
            {
                var set=step<40?s:(step==40?home:h);
                set[field]=Math.Max(0,Math.Min(10,v-step));
                step+=10;
            }
            var parser=new JavaScriptSerializer();
            if(Progress(parser.DeserializeObject(parser.Serialize(root)))!=v)
                throw new InvalidDataException("Quest reading: "+v);
        }
        File.WriteAllText(suite,"PASS 101 simulated save states (0 through 100)\r\n");
        quests.SetItemChecked(99,true);
        if(marks.Count!=1 || !File.ReadAllLines(ticks)[99].StartsWith("[x] 100"))
            throw new InvalidDataException("Manual check failed");
        quests.SetItemChecked(99,false);
        if(marks.Count!=0 || !File.ReadAllLines(ticks)[99].StartsWith("[ ] 100"))
            throw new InvalidDataException("Manual uncheck failed");
        File.AppendAllText(suite,"PASS Manual check and uncheck on disposable checklist\r\n");
    }

    string FindGame()
    {
        string expected=Resource("Soul-do.exe.hash");
        foreach(string candidate in Paths)
        {
            if(!File.Exists(candidate))continue;
            using(var file=File.OpenRead(candidate))
            using(var hash=SHA256.Create())
                if(BitConverter.ToString(hash.ComputeHash(file)).Replace("-","")==expected)return candidate;
        }
        throw new IOException("Hindi nakita ang katugmang Soul-do v231. I-install muna ang laro o ilagay ang tester sa tabi ng portable na Soul-do.exe.");
    }
    void Launch()
    {
        play.Enabled=false;
        try
        {
            SaveNote();
            SaveMarks();
            var exe=FindGame();
            prefix=Path.Combine(folder,DateTime.Now.ToString("yyyy-MM-dd_HH-mm-ss-fff"));
            var start=new ProcessStartInfo(exe);
            start.WorkingDirectory=Path.GetDirectoryName(exe);
            start.UseShellExecute=false;
            start.EnvironmentVariables["APPDATA"]=saves;
            start.EnvironmentVariables["LOCALAPPDATA"]=saves;
            start.Arguments="--windowed --resolution 1280x720 --print-fps --log-file \""+prefix+".log\"";
            if(demo)start.Arguments+=" --max-fps 60 --audio-driver Dummy --quit-after 420";
            memory=new StreamWriter(prefix+".csv",false,Encoding.UTF8);
            memory.WriteLine("seconds,working_set_MiB,private_memory_MiB");
            memory.AutoFlush=true;
            game=Process.Start(start);
            if(game==null)throw new IOException("Hindi nagbukas ang laro.");
            elapsed.Restart();
            seconds=0;
            peak=0;
            state.Text="Test profile   /   "+(exe==Installed?"Installed":"Portable")+"\nTiyaking Low ang graphics sa laro.";
            status.Text="Sinisimulan ang laro…";
            timer.Start();
        }
        catch(Exception e)
        {
            if(memory!=null) memory.Dispose();
            play.Enabled=true;
            if(demo) throw;
            MessageBox.Show(e.Message,Title);
        }
    }
    void Sample()
    {
        seconds=(int)elapsed.Elapsed.TotalSeconds;
        int mb=0;
        if(!game.HasExited)
        {
            try
            {
                game.Refresh();
                mb=(int)(game.WorkingSet64/1048576);
                peak=Math.Max(mb,peak);
                memory.WriteLine("{0},{1},{2}",seconds,mb,game.PrivateMemorySize64/1048576);
            }
            catch(InvalidOperationException) { return; }
            status.Text=String.Format("{0} min {1:D2} s    /    {2} MiB\n{3}", seconds/60, seconds%60,mb,
                seconds>=1800?"Umabot na sa 30 minuto ang session.":"Target sa laptop    30 minuto");
            if(seconds%10==0)RefreshCount();
            return;
        }
        timer.Stop();
        elapsed.Stop();
        memory.Dispose();
        memory=null;
        int result=game.ExitCode;
        game.Dispose();
        game=null;
        play.Enabled=true;
        play.Text="Ituloy ang test";
        RefreshCount();
        var rates=new List<int>();
        int faults=0;
        try
        {
            if(File.Exists(prefix+".log"))
            {
                foreach(var line in File.ReadLines(prefix+".log"))
                {
                    var hit=Regex.Match(line,@"Project FPS:\s*(\d+)");
                    if(hit.Success)rates.Add(int.Parse(hit.Groups[1].Value));
                    if(line.Contains("ERROR:")||line.Contains("SCRIPT ERROR"))faults++;
                }
            }
            double total=0;
            foreach(int sample in rates)total+=sample;
            rates.Sort();
            string fps=rates.Count==0?"Walang FPS reading":String.Format(CultureInfo.InvariantCulture,
                "{0:F1} FPS average   /   {1}–{2} FPS   /   {3} samples",total/rates.Count,rates[0],rates[rates.Count-1],rates.Count);
            state.Text="Natapos ang session   /   "+seconds+" s    •    "+peak+" MiB peak\n"+fps;
            status.Text=(result==0 && faults==0?"Normal ang pagsara":"Suriin ang log ng laro")+
                "    /    "+faults+" error lines\nKasama sa oras ang menu at mga pause.";
            WriteReport(prefix+"-result.txt",state.Text+"\r\n"+status.Text+"\r\nExit "+result+
                "\r\n"+saved.Text+"\r\n"+counts.Text+"\r\n"+(demo?"Automated launcher test":"Player session"));
            if(demo)
            {
                if(result!=0 || faults!=0 || rates.Count<1 || marks.Count!=0 || peak==0)
                    throw new IOException("Launcher test failed.");
                using(var bitmap=new Bitmap(Width,Height))
                {
                    DrawToBitmap(bitmap,new Rectangle(Point.Empty,Size));
                    bitmap.Save(Path.Combine(folder,"preview.png"));
                }
                Close();
            }
        }
        catch(Exception e)
        {
            if(demo) { File.WriteAllText(Path.Combine(folder,"failure.txt"),e.Message);Environment.ExitCode=1;Close(); }
            else MessageBox.Show(e.Message,Title);
        }
    }

    [STAThread]
    static int Main(string[] args)
    {
        bool test=args.Length==1 && args[0]=="--self-test";
        if(args.Length!=0 && !test)return 2;
        try
        {
            Application.SetUnhandledExceptionMode(UnhandledExceptionMode.ThrowException);
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            using(var single=new System.Threading.Mutex(false,test?null:@"Local\Soul-do-Playtest-v231"))
            using(var panel=new Playtest(test))
            {
                bool acquired=false;
                if(!test)try { acquired=single.WaitOne(0); } catch(System.Threading.AbandonedMutexException) { acquired=true; }
                if(!test && !acquired)
                {
                    MessageBox.Show("May bukas nang PC Playtest. Balikan ang unang window.",Title);
                    return 0;
                }
                if(test)panel.Shown+=delegate {panel.TestChecklist();panel.Launch();};
                Application.Run(panel);
                if(!test)single.ReleaseMutex();
            }
            return Environment.ExitCode;
        }
        catch(Exception e)
        {
            if(!test)MessageBox.Show(e.Message,Title);else Console.Error.WriteLine(e.Message);
            return 1;
        }
    }
}
