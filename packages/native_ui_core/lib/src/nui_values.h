#pragma once
#import <Foundation/Foundation.h>

// Keep incomplete edits such as "-" and "0." as text. Accept both decimal
// separators so the software keyboard works across locales.
static BOOL nuiNumberEdit(NSString *text, BOOL decimal) {
  BOOL separated = NO;
  for (NSUInteger i = 0; i < text.length; i++) {
    unichar c = [text characterAtIndex:i];
    if (i == 0 && c == '-') continue;
    if (decimal && !separated && (c == '.' || c == ',')) {
      separated = YES;
    } else if (![NSCharacterSet.decimalDigitCharacterSet characterIsMember:c]) {
      return NO;
    }
  }
  return YES;
}

static CGFloat nuiChannel(NSInteger rgb, int shift) {
  return ((rgb >> shift) & 255) / 255.0;
}

static NSInteger nuiByte(CGFloat component) {
  return lround(MAX(0, MIN(1, component)) * 255);
}

static NSNumber *nuiRGB(CGFloat red, CGFloat green, CGFloat blue) {
  return @((nuiByte(red) << 16) | (nuiByte(green) << 8) | nuiByte(blue));
}

// Both frameworks expose the same contact hints under different prefixes.
#define NUI_CONTACT_HINTS(P) \
    @"name": P##Name, @"namePrefix": P##NamePrefix, @"givenName": P##GivenName, \
    @"middleName": P##MiddleName, @"familyName": P##FamilyName, @"nameSuffix": P##NameSuffix, \
    @"nickname": P##Nickname, @"jobTitle": P##JobTitle, @"organizationName": P##OrganizationName, \
    @"location": P##Location, @"fullStreetAddress": P##FullStreetAddress, \
    @"streetAddressLine1": P##StreetAddressLine1, @"streetAddressLine2": P##StreetAddressLine2, \
    @"addressCity": P##AddressCity, @"addressState": P##AddressState, \
    @"addressCityAndState": P##AddressCityAndState, @"sublocality": P##Sublocality, \
    @"countryName": P##CountryName
