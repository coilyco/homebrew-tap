class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.910.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aos-darwin-arm64"
    sha256 "dc4cfa9ec6bfd5ea5b45b5a1b86f190aebbf6034324dd34ae8bbbc34c81e3a68"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aoscompose-darwin-arm64"
      sha256 "dc4cfa9ec6bfd5ea5b45b5a1b86f190aebbf6034324dd34ae8bbbc34c81e3a68"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aosguard-darwin-arm64"
      sha256 "1fb63d5ccb4fd5553bb1c55cceaa8f5b8c4d230ad25550c355442a90d8cc3bd3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "165e283089db074395a1656d88e7aae293842847505214cd0c0f56241866afce"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aos-linux-amd64"
      sha256 "550fedf18125e3a861adc85559cb3b50da448d623c516940c8047d037b4427cf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aoscompose-linux-amd64"
        sha256 "550fedf18125e3a861adc85559cb3b50da448d623c516940c8047d037b4427cf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aosguard-linux-amd64"
        sha256 "b1c0e7ec26976c9aa97fff510ade39b60717fe720b44a03b028a3a9a3b33bfc3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/treehouse-linux-amd64"
        sha256 "1a4b47adff75cf846ba8ced1f3664deaf5573e64230a71f139bae7567a007ac8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aos-linux-arm64"
      sha256 "b1a2d374638db68777a59c03d5cf1cbfdfb22ae6899c8b392e3a8f78d05a5435"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aoscompose-linux-arm64"
        sha256 "b1a2d374638db68777a59c03d5cf1cbfdfb22ae6899c8b392e3a8f78d05a5435"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/aosguard-linux-arm64"
        sha256 "a94ba4803eebe8e1b0eabcaa0acbc8fb78f2de0a152bfa2deff240c218480b4c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.910.0/treehouse-linux-arm64"
        sha256 "43bc38eb8b6a00b4f9a5a8640f7ead7c5b6ce6565a78abb497559675871f859a"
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
