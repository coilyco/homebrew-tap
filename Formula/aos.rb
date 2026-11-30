class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.725.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aos-darwin-arm64"
    sha256 "d0a477815d94db56e1f10b6776cd07385574831903015c3bd28ca4876b90f619"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aoscompose-darwin-arm64"
      sha256 "d0a477815d94db56e1f10b6776cd07385574831903015c3bd28ca4876b90f619"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aosguard-darwin-arm64"
      sha256 "6735a93a4943f68f83202ce8e2d632ae601ef7d892c7cdda5f677a1819eb82a4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ea6de018249eec3819e6fa9f6a4038457847468eb4522946d3b7d863fa4cb9a9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aos-linux-amd64"
      sha256 "906b7dc4a673ab2983051d982de04148248b3a09a395b1a2329030ae4840ca21"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aoscompose-linux-amd64"
        sha256 "906b7dc4a673ab2983051d982de04148248b3a09a395b1a2329030ae4840ca21"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aosguard-linux-amd64"
        sha256 "81c0428794207b547e7faf366b00dbf836429f5af45df072d9467ad2911b369c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/treehouse-linux-amd64"
        sha256 "bc217e7c1133bf994e0929e4cd84bd1eefde69569a57fef8c2c364de5c465013"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aos-linux-arm64"
      sha256 "0e4c7ab94ba548fbe22ac79fec4c84decf4d2ca9058f73700c2dc747d936537b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aoscompose-linux-arm64"
        sha256 "0e4c7ab94ba548fbe22ac79fec4c84decf4d2ca9058f73700c2dc747d936537b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/aosguard-linux-arm64"
        sha256 "8a17adddac94a47bfc92df2269f564703da5e749a3ec9b7b8efb652e3e15d111"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.725.0/treehouse-linux-arm64"
        sha256 "b0bb5232d49a8018709edacd2b065a7919b55364f518be7f5736351a86f8c2cc"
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
