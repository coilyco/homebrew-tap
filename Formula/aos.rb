class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.890.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aos-darwin-arm64"
    sha256 "0c59c638b4e94eca86970eb6da1cca85fd89992165478b99c516ef2f76da469a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aoscompose-darwin-arm64"
      sha256 "0c59c638b4e94eca86970eb6da1cca85fd89992165478b99c516ef2f76da469a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aosguard-darwin-arm64"
      sha256 "2cd95e85ccbe3d8f86b7c4a900be08569c3d4440ce5aa5f2e2a848f29e044875"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "170aa6bf86621e4050749d71290067415aa9dfb53c7461e4c112180cb94549db"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aos-linux-amd64"
      sha256 "77f8860310b65d5a27c22d0cddce08c5cf810602b97cde6b371a2a93ffd9d15c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aoscompose-linux-amd64"
        sha256 "77f8860310b65d5a27c22d0cddce08c5cf810602b97cde6b371a2a93ffd9d15c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aosguard-linux-amd64"
        sha256 "ef628cc6ef853890f8539a332dba59627dfe00e7bfc975687f392f2f26adffa0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/treehouse-linux-amd64"
        sha256 "c396be5dfb0b297ed2e2205c708dea3118949fba09ddfd9b0f57825ebbb27d38"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aos-linux-arm64"
      sha256 "6d5ae4f5177c3f8f14df273d7c3576ccd5c9448ce24e50e20dd507b8c8f25a43"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aoscompose-linux-arm64"
        sha256 "6d5ae4f5177c3f8f14df273d7c3576ccd5c9448ce24e50e20dd507b8c8f25a43"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/aosguard-linux-arm64"
        sha256 "f7eb1a54700bfbe15f173687665e21885b9e4b81dceb6d7ac987c304f20a4d47"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.890.0/treehouse-linux-arm64"
        sha256 "9c45b386a373b570e35621b2948328f7a7f075e4288744149d4937a42995c5b4"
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
