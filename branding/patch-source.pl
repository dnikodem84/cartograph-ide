use strict;
use warnings;

sub patch {
  my ($path, $edit) = @_;
  local $/;
  open(my $in, '<', $path) or die "open $path: $!";
  binmode($in);
  my $text = <$in>;
  close($in);
  my $carriage_returns = ($text =~ s/\r\n/\n/g);
  my $count = $edit->(\$text);
  die "no match in $path" unless $count;
  $text =~ s/\n/\r\n/g if $carriage_returns;
  open(my $out, '>', $path) or die "write $path: $!";
  binmode($out);
  print $out $text;
  close($out);
}

my $company = $ENV{COMPANY_NAME} // '';
my $year = (localtime)[5] + 1900;

patch('src/vs/workbench/browser/parts/dialogs/dialogHandler.ts', sub {
  my $text = shift;
  my $options = "\t\t\tundefined,\n\t\t\tundefined,\n\t\t\t{ classes: ['cartograph-about'], markdownDetails: [{ markdown: { value: '(C) $year $company' } }] }\n";
  return $$text =~ s/(\t\t\tdetails,\n\t\t\t1)\n(\t\t\);\n\n\t\tif \(button === 0\))/$1,\n$options$2/;
});

patch('src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.contribution.ts', sub {
  my $text = shift;
  my $block = "\n\t\tif (!walkthroughID) {\n\t\t\tconst productWelcome = ['cartograph.welcome', 'cartographAccount.open'].find(id => !!CommandsRegistry.getCommand(id));\n\t\t\tif (productWelcome) {\n\t\t\t\tcommandService.executeCommand(productWelcome);\n\t\t\t\treturn;\n\t\t\t}\n\t\t}\n";
  return $$text =~ s/(\t\tconst activeEditor = editorService\.activeEditor;\n)/$1$block/;
});

patch('src/vs/platform/dialogs/electron-browser/dialog.ts', sub {
  my $text = shift;
  my $version = "const productVersion = (productService as unknown as { productVersion?: string }).productVersion;\n\tlet version = productVersion ? `\${productVersion} (base \${productService.version})` : productService.version;";
  return $$text =~ s/let version = productService\.version;/$version/;
});
