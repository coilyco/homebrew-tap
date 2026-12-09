class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.788.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aos-darwin-arm64"
    sha256 "179c710aefb7fb849bc3f2b986d90f754b848f767b32e07d5ce02a82334f4dfb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aoscompose-darwin-arm64"
      sha256 "179c710aefb7fb849bc3f2b986d90f754b848f767b32e07d5ce02a82334f4dfb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aosguard-darwin-arm64"
      sha256 "fd29b694230c27096f5c1c71b70276ce1049eb4a5b08d64a36c4aaa586baf408"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cfa91c39f69128e4c799f3539f2833cc7d7fcc88319d237b7fe46626bc2ea3b3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aos-linux-amd64"
      sha256 "944f6ee00061c7374f808d90bacaf8143878db3265a96a3376ce351ccf3ae3d1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aoscompose-linux-amd64"
        sha256 "944f6ee00061c7374f808d90bacaf8143878db3265a96a3376ce351ccf3ae3d1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aosguard-linux-amd64"
        sha256 "0736119362381c926314b07e21b8d6829fc24ba90a6089c604ea1bd907e20af4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/treehouse-linux-amd64"
        sha256 "5166e2d5869314fbb4c868da6298988a62d057f39ea817c0f50c1401cd6b335f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aos-linux-arm64"
      sha256 "5821e840d7a45e8447684c4cd447d82d805ea46ef50570b8dfe345e37944004c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aoscompose-linux-arm64"
        sha256 "5821e840d7a45e8447684c4cd447d82d805ea46ef50570b8dfe345e37944004c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/aosguard-linux-arm64"
        sha256 "5cdbf6d6c4c835c431ec6d411632b1d9426fd501056b67ca7c1669f458c98add"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.788.0/treehouse-linux-arm64"
        sha256 "479759047a3332970a2d707781c9e821cb03d9744135c5c1461bf520dac8263c"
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
