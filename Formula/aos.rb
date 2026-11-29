class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.703.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aos-darwin-arm64"
    sha256 "73b7b8e47acaa3f45acecb9edd3a57dbc3c5912b2f43d38f9e604c2bf65a3a53"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aoscompose-darwin-arm64"
      sha256 "73b7b8e47acaa3f45acecb9edd3a57dbc3c5912b2f43d38f9e604c2bf65a3a53"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aosguard-darwin-arm64"
      sha256 "5ec0735421e4ce64be486a35a9e211196d73e3e87485504afcec757a1081a8a2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2c96f7c28eb3def22b739e7d00a9aa2cd4ac2f876498e23fb393369a3ca150f1"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aos-linux-amd64"
      sha256 "2e0b9fc83757243392177017fa450035fda14e70a606f899694fbaf992be7709"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aoscompose-linux-amd64"
        sha256 "2e0b9fc83757243392177017fa450035fda14e70a606f899694fbaf992be7709"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aosguard-linux-amd64"
        sha256 "deb3bd1d6bac4accdbc395457028371064685fefd143f58fe6f0720afe36c260"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/treehouse-linux-amd64"
        sha256 "b9ba15fc5e58b3ff8679fb397e3013d4fd6d5da5f1e940c59c81feb57e07e621"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aos-linux-arm64"
      sha256 "3762263534c712ad5ced689e8e886338704aa855e4b64b7e944cc8512ec062e1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aoscompose-linux-arm64"
        sha256 "3762263534c712ad5ced689e8e886338704aa855e4b64b7e944cc8512ec062e1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/aosguard-linux-arm64"
        sha256 "32f66b6fd0e98dba46c3696da6bc28c29e7cbcd43aa748f5462b3b2c7abf45b3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.703.0/treehouse-linux-arm64"
        sha256 "a06bc7da3a5a484321985efa69b3e0406961370033ff469a39c49c15091f3ce1"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
