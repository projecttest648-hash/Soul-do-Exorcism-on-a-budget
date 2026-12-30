using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Windows.Forms;

[assembly: AssemblyTitle("Soul-do Setup")]
[assembly: AssemblyProduct("Soul-do")]
[assembly: AssemblyVersion("249.0.0.0")]

public static class Setup
{
    const string Title = "Soul-do v249";
    const string Game = "Soul-do.exe";
    static readonly string[] Files = { Game, "GABAY.txt", "GODOT-NOTICES.txt", "CREDITS.txt" };
    static readonly Assembly Bundle = Assembly.GetExecutingAssembly();

    sealed class Layout
    {
        public readonly string Folder, Shortcut, Target;

        public Layout(string local, string desktop)
        {
            if (!Path.IsPathRooted(local) || !Path.IsPathRooted(desktop))
                throw new IOException("Windows did not provide a profile folder.");
            Folder = Path.Combine(local, "Programs", "Soul-do-v249");
            Shortcut = Path.Combine(desktop, Title + ".lnk");
            Target = Path.Combine(Folder, Game);
        }
    }

    static string Hash(string file)
    {
        using (var sha = SHA256.Create())
        using (var stream = File.OpenRead(file))
            return BitConverter.ToString(sha.ComputeHash(stream)).Replace("-", "");
    }

    static string Expected(string name)
    {
        using (var reader = new StreamReader(Bundle.GetManifestResourceStream(name + ".hash")))
            return reader.ReadToEnd().Trim();
    }

    static void Regular(string path)
    {
        if ((File.GetAttributes(path) & FileAttributes.ReparsePoint) != 0)
            throw new IOException("Please check this linked path before continuing.\n" + path);
    }

    // Read and write real Windows shortcuts, including those in the temporary test desktop.
    static void Shortcut(Layout site, bool create, string arguments)
    {
        if (!create) Regular(site.Shortcut);
        dynamic shell = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
        try
        {
            dynamic link = shell.CreateShortcut(site.Shortcut);
            try
            {
                if (create)
                {
                    link.TargetPath = site.Target;
                    link.WorkingDirectory = site.Folder;
                    link.Arguments = arguments;
                    link.Save();
                }
                else if (!String.Equals((string)link.TargetPath, site.Target, StringComparison.OrdinalIgnoreCase)
                    || !String.Equals((string)link.WorkingDirectory, site.Folder, StringComparison.OrdinalIgnoreCase)
                    || (string)link.Arguments != arguments)
                    throw new IOException("This shortcut has been changed. It has been left in place.\n" + site.Shortcut);
            }
            finally { Marshal.FinalReleaseComObject(link); }
        }
        finally { Marshal.FinalReleaseComObject(shell); }
    }

    static void Verify(Layout site, bool shortcut, string arguments, bool requireAll)
    {
        if (Directory.Exists(site.Folder)) Regular(site.Folder);
        foreach (string name in Files)
        {
            string file = Path.Combine(site.Folder, name);
            if (Directory.Exists(file)) throw new IOException("Unexpected folder: " + file);
            if (!requireAll && !File.Exists(file)) continue;
            Regular(file);
            if (Hash(file) != Expected(name))
                throw new IOException("Another version or modified file was found. Your file is unchanged.\n" + file);
        }
        if (shortcut && (requireAll || File.Exists(site.Shortcut))) Shortcut(site, false, arguments);
    }

    static void Install(Layout site, bool shortcut, string arguments)
    {
        Verify(site, shortcut, arguments, false);
        Directory.CreateDirectory(site.Folder);
        Regular(site.Folder);
        foreach (string name in Files)
        {
            string file = Path.Combine(site.Folder, name);
            if (File.Exists(file)) continue;
            string staging = file + "." + Guid.NewGuid().ToString("N") + ".partial";
            var stream = new FileStream(staging, FileMode.CreateNew, FileAccess.Write);
            try
            {
                using (stream)
                using (var source = Bundle.GetManifestResourceStream(name)) source.CopyTo(stream);
                if (Hash(staging) != Expected(name)) throw new IOException("Verification failed for " + name);
                File.Move(staging, file);
            }
            finally { if (File.Exists(staging)) File.Delete(staging); }
        }
        if (shortcut && !File.Exists(site.Shortcut)) Shortcut(site, true, arguments);
        Verify(site, shortcut, arguments, true);
    }

    static void Uninstall(Layout site, bool shortcut, string arguments)
    {
        // Preflight the entire fixed list before removing anything. Never enumerate a save directory.
        // A just-closed game or a Windows scanner can briefly hold the executable.
        // Retry only sharing/lock violations, rechecking content on every attempt.
        var elapsed = Stopwatch.StartNew();
        while (true)
        {
            try
            {
                Verify(site, shortcut, arguments, false);
                if (File.Exists(site.Target))
                {
                    using (File.Open(site.Target, FileMode.Open, FileAccess.ReadWrite, FileShare.None)) { }
                    File.Delete(site.Target);
                }
                break;
            }
            catch (IOException e)
            {
                int code = e.HResult & 0xffff;
                if (code != 32 && code != 33) throw;
                if (elapsed.Elapsed.TotalSeconds >= 8)
                    throw new IOException("Soul-do is still in use. Close the game and try Uninstall again.", e);
                System.Threading.Thread.Sleep(250);
            }
        }
        foreach (string name in Files)
        {
            if (name == Game) continue;
            string file = Path.Combine(site.Folder, name);
            if (File.Exists(file)) File.Delete(file);
        }
        if (shortcut && File.Exists(site.Shortcut)) File.Delete(site.Shortcut);
        if (Directory.Exists(site.Folder) && Directory.GetFileSystemEntries(site.Folder).Length == 0)
            Directory.Delete(site.Folder, false);
    }

    // There is intentionally no user-supplied path or unattended removal option.
    // The developer test runs Godot against this installer's own payload.
    // It never supplies a destination or a profile to the install/uninstall code.
    public static int TestReinstall(Action<string,string> testSlot)
    {
        if (testSlot == null) throw new ArgumentNullException("testSlot");
        string roaming = Environment.GetEnvironmentVariable("APPDATA");
        string local = Environment.GetEnvironmentVariable("LOCALAPPDATA");
        try { return Exercise(true, testSlot); }
        finally
        {
            Environment.SetEnvironmentVariable("APPDATA", roaming);
            Environment.SetEnvironmentVariable("LOCALAPPDATA", local);
        }
    }

    static int Exercise(bool full, Action<string,string> testSlot = null)
    {
        string root = Path.Combine(Path.GetTempPath(), "SoulDo-Test-" + Guid.NewGuid().ToString("N"));
        string desktop = Path.Combine(root, "Desktop");
        string local = Path.Combine(root, "Local");
        string profile = Path.Combine(root, "Soul-do-Setup-qa");
        string log = Path.Combine(root, "launch.log");
        string record = Path.Combine(root, "result.txt");
        string args = "--audio-driver Dummy --windowed --resolution 1024x576 --quit-after 180 --log-file \"" + log + "\"";
        Directory.CreateDirectory(desktop);
        var site = new Layout(local, desktop);
        if (!full)
        {
            Install(site, false, "");
            Uninstall(site, false, "");
            Directory.Delete(Path.GetDirectoryName(site.Folder), false);
            Directory.Delete(local, false);
            Directory.Delete(desktop, false);
            Directory.Delete(root, false);
            return 0;
        }
        Directory.CreateDirectory(profile);
        Environment.SetEnvironmentVariable("APPDATA", profile);
        Environment.SetEnvironmentVariable("LOCALAPPDATA", local);
        try
        {
            Install(site, true, args);
            File.WriteAllText(record, "PASS Install and verify four files and desktop shortcut\n");
            var launch = new ProcessStartInfo(site.Shortcut) {
                UseShellExecute = true, WorkingDirectory = site.Folder, WindowStyle = ProcessWindowStyle.Hidden
            };
            using (var p = Process.Start(launch))
            {
                if (p == null || !p.WaitForExit(120000) || p.ExitCode != 0)
                    throw new IOException("Test launch failed or timed out.");
            }
            string text = File.ReadAllText(log);
            if (!text.Contains("Godot Engine") || text.Contains("ERROR:") || text.Contains("SCRIPT ERROR"))
                throw new IOException("Check launch.log");
            File.AppendAllText(record, "PASS Launch from shortcut and normal exit\n");

            if (testSlot != null)
            {
                testSlot(site.Target, "write");
                File.AppendAllText(record, "PASS Create slot 1 in Avenida before uninstall\n");
            }
            string guide = Path.Combine(site.Folder, "GABAY.txt");
            File.Delete(guide);
            Install(site, true, args);
            File.AppendAllText(record, "PASS Restore missing guide\n");
            string marker = Path.Combine(profile, "test-save.marker");
            string foreign = Path.Combine(site.Folder, "user-file.marker");
            File.WriteAllText(marker, "test save");
            File.WriteAllText(foreign, "unrelated data");
            // Make a temporary, reversible content change in this disposable install.
            byte[] original = File.ReadAllBytes(guide);
            File.AppendAllText(guide, "changed");
            bool refused = false;
            try { Uninstall(site, true, args); }
            catch (IOException) { refused = true; }
            if (!refused || !File.Exists(site.Target) || !File.Exists(site.Shortcut))
                throw new IOException("Changed content was not protected.");
            File.WriteAllBytes(guide, original);
            File.AppendAllText(record, "PASS A modified file stopped removal before any game file was deleted\n");
            using (var pending = File.Open(site.Target, FileMode.Open, FileAccess.Read, FileShare.Read))
            {
                var release = new System.Threading.Thread(delegate() {
                    System.Threading.Thread.Sleep(1200);
                    pending.Dispose();
                });
                release.Start();
                try { Uninstall(site, true, args); }
                finally { release.Join(); }
            }
            File.AppendAllText(record, "PASS Wait for a temporary file lock without forcing the game to close\n");
            foreach (string name in Files)
                if (File.Exists(Path.Combine(site.Folder, name))) throw new IOException("File left behind: " + name);
            if (File.Exists(site.Shortcut) || File.ReadAllText(marker) != "test save"
                || File.ReadAllText(foreign) != "unrelated data")
                throw new IOException("Preservation or shortcut check failed.");
            File.AppendAllText(record, "PASS Uninstall, remove shortcut and retain profile marker and unrelated file\n");
            File.Delete(foreign);
            Uninstall(site, true, args);
            if (Directory.Exists(site.Folder)) throw new IOException("Cleanup failed.");
            File.AppendAllText(record, "PASS Repeat removal and clean empty game directory\n");

            Install(site, true, args);
            if (File.ReadAllText(marker) != "test save")
                throw new IOException("Reinstall changed the test profile.");
            if (testSlot != null)
            {
                testSlot(site.Target, "read");
                File.AppendAllText(record, "PASS Reload Avenida slot after reinstall\n");
            }
            Uninstall(site, true, args);
            if (Directory.Exists(site.Folder) || File.Exists(site.Shortcut) || File.ReadAllText(marker) != "test save")
                throw new IOException("Reinstall cleanup failed.");
            File.AppendAllText(record, "PASS Reinstall and final removal\n");
            return 0;
        }
        catch (Exception e)
        {
            File.AppendAllText(record, "FAIL " + e.Message + "\n");
            return 1;
        }
    }

    static DialogResult Maintain(Layout site)
    {
        using (var dialog = new Form {
            Text = Title, FormBorderStyle = FormBorderStyle.FixedDialog, StartPosition = FormStartPosition.CenterScreen,
            MaximizeBox = false, MinimizeBox = false, ClientSize = new System.Drawing.Size(482, 190)
        })
        {
            dialog.Controls.Add(new Label {
                Text = "Soul-do v249 is installed.\nRepair restores missing files. Uninstall keeps your saves.",
                AutoSize = false, Left = 20, Top = 20, Width = 444, Height = 50
            });
            dialog.Controls.Add(new TextBox {
                Text = site.Folder, ReadOnly = true, Left = 20, Top = 75, Width = 440, TabStop = false
            });
            var repair = new Button { Text = "Repair", Left = 20, Top = 126, Width = 134, Height = 36, DialogResult = DialogResult.Yes };
            var remove = new Button { Text = "Uninstall", Left = 173, Top = 126, Width = 134, Height = 36, DialogResult = DialogResult.No };
            var cancel = new Button { Text = "Cancel", Left = 326, Top = 126, Width = 134, Height = 36, DialogResult = DialogResult.Cancel };
            dialog.Controls.AddRange(new Control[] { repair, remove, cancel });
            dialog.CancelButton = cancel;
            dialog.AcceptButton = cancel;
            return dialog.ShowDialog();
        }
    }

    [STAThread]
    public static int Main(string[] args)
    {
        try
        {
            if (args.Length == 1 && args[0] == "--test-extract") return Exercise(false);
            if (args.Length == 1 && args[0] == "--test-lifecycle") return Exercise(true);
            if (args.Length != 0) return 2;
            var site = new Layout(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory));
            if (File.Exists(site.Target) || File.Exists(site.Shortcut))
            {
                var choice = Maintain(site);
                if (choice == DialogResult.Cancel) return 0;
                if (choice == DialogResult.No)
                {
                    if (MessageBox.Show("Close Soul-do first. Remove the game files and desktop shortcut?\n\n"
                        + site.Folder + "\n\nYour saved games, evidence and settings will stay on this PC.",
                        "Uninstall Soul-do v249", MessageBoxButtons.YesNo, MessageBoxIcon.Warning,
                        MessageBoxDefaultButton.Button2) != DialogResult.Yes) return 0;
                    Uninstall(site, true, "");
                    MessageBox.Show("Soul-do v249 removed. Your saves are still on this PC.", Title);
                    return 0;
                }
            }
            else if (MessageBox.Show("Install Soul-do v249 for this user?\n\n" + site.Folder
                + "\n\nA desktop shortcut will be created. Your saved games stay in your profile.",
                Title, MessageBoxButtons.OKCancel, MessageBoxIcon.Question) != DialogResult.OK) return 0;
            Install(site, true, "");
            MessageBox.Show("Open Soul-do v249 from your desktop.\n\nKeep this setup file to repair or uninstall the game.", Title);
            return 0;
        }
        catch (Exception e)
        {
            if (args.Length == 0) MessageBox.Show(e.Message, "Soul-do Setup", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return 1;
        }
    }
}
